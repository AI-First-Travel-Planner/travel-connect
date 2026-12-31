import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/links/incoming_link_source.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/shared/community/presentation/community_widgets.dart';
import '../../../core/shared/community/state/community_providers.dart';
import '../../../core/shared/community/state/trip_link_controller.dart';
import '../../../core/shared/trip_members/state/my_join_requests_controller.dart';
import '../../../core/widgets/app_widgets.dart';

const _codeLength = 6;

/// Tên miền rồi tới `/`: link chép thiếu `https://`.
final _bareLink = RegExp(r'[A-Za-z0-9]\.[A-Za-z]{2,}(?::\d+)?/');

bool _isLink(String word) => word.contains('://') || _bareLink.hasMatch(word);

/// Mã tham gia trong [text]. Người dùng hay chép cả link mời, hoặc cả câu có mã. Chữ trong link khác không phải mã: mỗi
/// lần gửi mã sai tốn một lượt nhập (TASK-235 §6 luật 3).
String? _codeIn(String text) {
  final linked = RegExp(r'/j/([A-Za-z0-9]{6})\b').firstMatch(text)?.group(1);
  final whole = text.replaceAll(RegExp(r'[\s-]'), '');
  final found = linked ??
      (RegExp(r'^[A-Za-z0-9]{6}$').hasMatch(whole)
          ? whole
          // Cụm đứng riêng: có chữ tiếng Việt liền kề thì là một phần của từ, không phải mã.
          : RegExp(r'(?<![\p{L}\p{M}\p{N}])[A-Za-z0-9]{6}(?![\p{L}\p{M}\p{N}])', unicode: true)
              .allMatches(text.split(RegExp(r'\s+')).where((word) => !_isLink(word)).join(' '))
              .lastOrNull
              ?.group(0));
  return found?.toUpperCase();
}

/// Mở bằng mã hoặc link (RD-13k). Mã: gửi yêu cầu vào chuyến, xong về Chuyến đi của tôi, chờ trưởng nhóm đồng ý.
/// Link chia sẻ chuyến: giao cho khung app mở như khi bấm "Mở app" ở trang chờ (TASK-195), màn này không gọi máy chủ.
class JoinTripScreen extends ConsumerStatefulWidget {
  const JoinTripScreen({super.key});

  @override
  ConsumerState<JoinTripScreen> createState() => _JoinTripScreenState();
}

class _JoinTripScreenState extends ConsumerState<JoinTripScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  /// Token của link đang nằm trong ô; `null` là ô trống hoặc đang có mã.
  String? get _linkToken => tripLinkIn(_code.text)?.token;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (!mounted) return;
    final found = text == null ? null : tripLinkIn(text)?.link ?? _codeIn(text);
    if (found != null) _code.value = _valueOf(found);
    setState(() => _error = found == null ? context.l10n.joinTripPasteNothing : null);
  }

  void _go() {
    final token = _linkToken;
    if (token == null) {
      _submit();
    } else if (!_busy) {
      ref.read(tripLinkControllerProvider).open(token);
    }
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
    final hasLink = _linkToken != null;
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
                      label: l.joinTripField,
                      error: _error,
                      childReadsLabel: true,
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              label: l.joinTripField,
                              child: TextField(
                                controller: _code,
                                autofocus: true,
                                autocorrect: false,
                                enableSuggestions: false,
                                keyboardType: TextInputType.visiblePassword,
                                textCapitalization: TextCapitalization.characters,
                                textInputAction: TextInputAction.done,
                                inputFormatters: const [_CodeOrLinkFormatter()],
                                style: (hasLink ? AppTypography.body : AppTypography.numeral)
                                    .copyWith(color: AppColors.textPrimary),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: l.joinTripHint,
                                  hintStyle: AppTypography.body.copyWith(color: AppColors.textMuted),
                                ),
                                onChanged: (_) => setState(() => _error = null),
                                onSubmitted: (_) => _go(),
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
                      label: hasLink
                          ? l.joinTripOpenLink
                          : _code.text.isEmpty
                          ? l.joinTripContinue
                          : L10n.noticeSendRequest,
                      block: true,
                      busy: _busy,
                      onPressed: hasLink || _code.text.length == _codeLength ? _go : null,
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

TextEditingValue _valueOf(String text) =>
    TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));

/// Mã: viết hoa, bỏ ký tự ngoài chữ và số, tối đa 6 ký tự. Link chia sẻ chuyến chỉ vào được khi dán, giữ nguyên chữ.
class _CodeOrLinkFormatter extends TextInputFormatter {
  const _CodeOrLinkFormatter();

  static String clean(String text) {
    final kept = text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    return kept.length > _codeLength ? kept.substring(0, _codeLength) : kept;
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final link = tripLinkIn(newValue.text)?.link;
    if (link != null) return link == newValue.text ? newValue : _valueOf(link);
    // Sửa dở một link thì bỏ hết, để mảnh còn lại không thành mã gửi được. Chọn hết rồi gõ thì tính như mới.
    final old = oldValue.selection;
    final replacesAll = old.isValid && old.start == 0 && old.end == oldValue.text.length;
    if (!replacesAll && tripLinkIn(oldValue.text) != null) return _valueOf('');
    if (_isLink(newValue.text)) {
      final code = _codeIn(newValue.text);
      return code == null ? oldValue : _valueOf(code);
    }
    final text = clean(newValue.text);
    return text == newValue.text ? newValue : _valueOf(text);
  }
}
