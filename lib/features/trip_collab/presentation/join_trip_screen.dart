import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/trip_members/state/my_join_requests_controller.dart';
import '../../../core/widgets/app_widgets.dart';

const _codeLength = 6;

/// Tham gia chuyến đi bằng mã (RD-13k). Gửi xong về Chuyến đi của tôi, chờ trưởng nhóm đồng ý.
class JoinTripScreen extends ConsumerStatefulWidget {
  const JoinTripScreen({super.key});

  @override
  ConsumerState<JoinTripScreen> createState() => _JoinTripScreenState();
}

class _JoinTripScreenState extends ConsumerState<JoinTripScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (!mounted || text == null) return;
    final code = _codeIn(text);
    if (code == null) return;
    _code.value = TextEditingValue(text: code, selection: TextSelection.collapsed(offset: code.length));
    setState(() => _error = null);
  }

  /// Người dùng hay chép cả link mời, hoặc cả câu có mã. Không thấy mã thì `null`, để ô giữ nguyên: mỗi lần gửi mã sai
  /// tốn một lượt nhập.
  static String? _codeIn(String text) {
    final linked = RegExp(r'/j/([A-Za-z0-9]{6})\b').firstMatch(text)?.group(1);
    final whole = text.replaceAll(RegExp(r'[\s-]'), '');
    final found = linked ??
        (RegExp(r'^[A-Za-z0-9]{6}$').hasMatch(whole)
            ? whole
            // Cụm đứng riêng: có chữ tiếng Việt liền kề thì là một phần của từ, không phải mã.
            : RegExp(r'(?<![\p{L}\p{M}\p{N}])[A-Za-z0-9]{6}(?![\p{L}\p{M}\p{N}])', unicode: true)
                .allMatches(text)
                .lastOrNull
                ?.group(0));
    return found?.toUpperCase();
  }

  Future<void> _submit() async {
    if (_busy || _code.text.length != _codeLength) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final root = rootMessengerOf(context);
    final navigator = ref.read(communityNavigatorProvider);
    final result = await ref.read(myJoinRequestsProvider.notifier).submit(_code.text);
    if (!mounted) return;
    final l = context.l10n;
    setState(() => _busy = false);
    switch (result) {
      case null:
        break;
      case Ok(value: JoinSubmission(:final ownerName, alreadyWaiting: true)):
        setState(() => _error = l.joinTripWaiting(ownerName));
      case Ok(value: JoinSubmission(:final ownerName)):
        final routes = Navigator.of(context);
        routes.popUntil((route) => route.isFirst);
        root
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l.joinTripSent(ownerName))));
        await navigator.openMyTrips(routes.context);
      case Err(failure: ApiFailure(code: 'TRIP_MEMBER_ALREADY_EXISTS')):
        setState(() => _error = l.joinTripAlreadyIn);
      case Err(:final failure):
        setState(() => _error = communityFailureText(context, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Hết phiên thì mã đang gõ của người trước cũng bỏ.
    ref.listen(communitySessionProvider, (_, _) => _code.clear());
    // Giữ danh sách yêu cầu trong lúc ở màn, để biết đã xin vào chuyến này chưa.
    ref.watch(myJoinRequestsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: l.joinTripTitle, onBack: () => Navigator.of(context).maybePop()),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSize.layoutGutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.joinTripBody, style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpace.s4),
                    AppField(
                      label: L10n.noticeCodeLabel,
                      error: _error,
                      childReadsLabel: true,
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              label: L10n.noticeCodeLabel,
                              child: TextField(
                                controller: _code,
                                autofocus: true,
                                autocorrect: false,
                                enableSuggestions: false,
                                keyboardType: TextInputType.visiblePassword,
                                textCapitalization: TextCapitalization.characters,
                                textInputAction: TextInputAction.done,
                                inputFormatters: const [_CodeFormatter()],
                                style: AppTypography.numeral.copyWith(color: AppColors.textPrimary),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: l.joinTripHint,
                                  hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                                ),
                                onChanged: (_) => setState(() => _error = null),
                                onSubmitted: (_) => _submit(),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _paste,
                            tooltip: l.joinTripPaste,
                            constraints: const BoxConstraints(minWidth: AppSize.touchMin, minHeight: AppSize.touchMin),
                            icon: Icon(Icons.content_paste, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.s5),
                    AppButton(
                      label: L10n.noticeSendRequest,
                      block: true,
                      busy: _busy,
                      onPressed: _code.text.length == _codeLength ? _submit : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Viết hoa, bỏ ký tự ngoài chữ và số, tối đa 6 ký tự.
class _CodeFormatter extends TextInputFormatter {
  const _CodeFormatter();

  static String clean(String text) {
    final kept = text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    return kept.length > _codeLength ? kept.substring(0, _codeLength) : kept;
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = clean(newValue.text);
    if (text == newValue.text) return newValue;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
