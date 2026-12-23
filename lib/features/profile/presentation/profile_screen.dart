import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/travel_profile.dart';
import '../../../core/result/failure.dart';
import '../../../core/result/result.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';
import '../../../core/widgets/state_view.dart';
import '../domain/travel_preferences.dart';
import '../state/travel_profile_controller.dart';

/// Hồ sơ du lịch (RD-73): sở thích, phong cách, phương tiện, ngân sách thường dùng và tuổi. Mọi mục bỏ trống được;
/// chuyến mới không chọn riêng thì dùng hồ sơ. Đọc và lưu qua `/account/me/travel-profile` (TASK-014);
/// phương tiện chọn một. Prototype: `spikes/design/man-73.js` (`SCREEN.profile`).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  /// Field trong body `PUT` có chỗ báo lỗi trên màn (TASK-014 §7).
  static const _fields = {'age', 'interests', 'travelStyle', 'usualBudgetVnd', 'preferredTransport'};

  /// Hồ sơ máy chủ trả về gần nhất: mốc để biết có thay đổi chưa lưu.
  TravelPreferences? _base;
  TravelPreferences _edit = TravelPreferences.empty;
  bool _saving = false;

  /// Câu lỗi theo field từ `422 ACCOUNT_PROFILE_INVALID`; sửa mục đó thì bỏ.
  final Map<String, String> _fieldErrors = {};

  bool get _dirty => _base != null && _edit != _base;

  /// Nhận hồ sơ máy chủ mới (đọc xong hoặc lưu xong): làm mốc, và chép sang `AppState.profile` cho RD-31.
  void _adopt(TravelPreferences server) {
    if (identical(_base, server)) return;
    _base = server;
    _edit = server;
    _fieldErrors.clear();
    final app = AppScope.read(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => app.saveProfile(server.toLegacy()));
  }

  void _set(TravelPreferences next, String field) => setState(() {
        _edit = next;
        _fieldErrors.remove(field);
      });

  Future<void> _back() async {
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showAppDialog(
      context: context,
      title: L10n.profileLeaveTitle,
      cancel: L10n.profileStay,
      confirm: L10n.profileDiscard,
      destructive: true,
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_saving || !_dirty) return;
    setState(() {
      _saving = true;
      _fieldErrors.clear();
    });
    final result = await ref.read(travelProfileControllerProvider.notifier).save(_edit);
    if (!mounted) return;
    setState(() => _saving = false);
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case Ok():
        messenger.showSnackBar(const SnackBar(content: Text(L10n.profileSaved)));
      case Err(:final failure):
        final known = failure is ApiFailure
            ? failure.fieldErrors.where((e) => _fields.contains(e.field)).toList()
            : const <FieldError>[];
        if (known.isNotEmpty) {
          setState(() {
            for (final e in known) {
              _fieldErrors[e.field] = e.messageVi;
            }
          });
        } else {
          // Kể cả 422 chỉ có field ngoài màn: báo lỗi chung, giữ lựa chọn đang sửa.
          final l10n = context.l10n;
          messenger.showSnackBar(SnackBar(
            content: Text(failure is OfflineFailure ? l10n.stateOfflineMessage : l10n.stateErrorMessage),
          ));
        }
    }
  }

  Future<void> _openMove() => showAppSheet<void>(
        context: context,
        child: _MoveSheet(
          selected: _edit.transport,
          onPick: (m) => _set(_edit.copyWith(transport: m), 'preferredTransport'),
        ),
      );

  Future<void> _openMoney() => showAppSheet<void>(
        context: context,
        child: _MoneySheet(
          value: _edit.budgetVnd,
          onChanged: (v) => _set(_edit.copyWith(budgetVnd: v), 'usualBudgetVnd'),
        ),
      );

  Future<void> _openAge() => showAppSheet<void>(
        context: context,
        child: _AgeSheet(
          value: _edit.age,
          onChanged: (v) => _set(_edit.copyWith(age: v), 'age'),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(travelProfileControllerProvider);
    final loaded = switch (profile) {
      AsyncData(:final value) when !profile.isLoading => value,
      _ => null,
    };
    if (loaded != null) _adopt(loaded);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppHeader(title: L10n.profileTitle, onBack: _back),
              Expanded(
                child: profile.when(
                  // Thử lại sau lỗi phải hiện đang tải, không giữ câu lỗi cũ trong lúc đọc lại.
                  skipLoadingOnRefresh: false,
                  // Đang lưu thì khoá form: lưu xong màn nhận hồ sơ máy chủ, chạm lúc này sẽ mất mà không báo.
                  data: (_) => AbsorbPointer(absorbing: _saving, child: _form()),
                  loading: () => const StateView.loading(),
                  error: (error, _) => StateView.failure(
                    error,
                    onRetry: () => ref.read(travelProfileControllerProvider.notifier).retry(),
                  ),
                ),
              ),
              if (loaded != null)
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: SafeArea(
                    top: false,
                    child: AppButton(
                      label: L10n.profileSave,
                      block: true,
                      busy: _saving,
                      onPressed: _dirty ? _save : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form() {
    final edit = _edit;
    final transport = edit.transport;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpace.s4),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpace.s1),
          child: Text(
            L10n.profileNote,
            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary, height: 23 / 15),
          ),
        ),
        _SectionHead(
          title: L10n.profileLikes,
          onClear: edit.interests.isEmpty ? null : () => _set(edit.copyWith(interests: const {}), 'interests'),
        ),
        _LikeGrid(
          likes: {for (final i in edit.interests) i.index},
          onToggle: (i) => _set(edit.toggleInterest(TravelInterest.values[i]), 'interests'),
        ),
        _FieldError(_fieldErrors['interests']),
        _SectionHead(
          title: L10n.profileStyle,
          onClear: edit.style == null ? null : () => _set(edit.copyWith(style: null), 'travelStyle'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s1),
          child: Row(
            children: [
              for (var i = 0; i < TravelOptions.styles.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpace.s2),
                Expanded(
                  child: _StyleButton(
                    label: TravelOptions.styles[i],
                    on: edit.style?.index == i,
                    onTap: () => _set(edit.toggleStyle(TravelStyle.values[i]), 'travelStyle'),
                  ),
                ),
              ],
            ],
          ),
        ),
        _FieldError(_fieldErrors['travelStyle']),
        const _SectionTitle(title: L10n.profileOther),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: AppShadows.card,
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.directions_bus_outlined,
                  title: L10n.profileMove,
                  value: transport == null ? '' : _transportLabel(transport),
                  onTap: _openMove,
                ),
                _FieldError(_fieldErrors['preferredTransport']),
                _InfoRow(
                  icon: Icons.payments_outlined,
                  title: L10n.profileMoney,
                  value: edit.budgetVnd == null ? '' : money(edit.budgetVnd!),
                  onTap: _openMoney,
                ),
                _FieldError(_fieldErrors['usualBudgetVnd']),
                _InfoRow(
                  icon: Icons.person_outline,
                  title: L10n.profileAge,
                  value: edit.age == null ? '' : L10n.profileAgeValue(edit.age!),
                  onTap: _openAge,
                ),
                _FieldError(_fieldErrors['age']),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Tên chip của phương tiện: nhóm đi xa trước ("Ô tô cá nhân" cùng tên ở hai nhóm).
String _transportLabel(TransportMode mode) {
  final far = TransportMode.far.indexOf(mode);
  return far >= 0 ? TravelOptions.moveFar[far] : TravelOptions.moveNear[TransportMode.near.indexOf(mode)];
}

/// Câu lỗi theo field của máy chủ, ngay dưới mục (TASK-014 §7). Không có lỗi thì không chiếm chỗ.
class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.error),
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, this.onClear});

  final String title;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.only(left: AppSpace.s4, right: AppSpace.s2),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ),
            if (onClear != null)
              AppButton(
                label: L10n.profileClear,
                variant: AppButtonVariant.text,
                onPressed: onClear,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s3, 20, 10),
      child: Text(
        title,
        style: AppTypography.subtitle.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      ),
    );
  }
}

class _LikeGrid extends StatelessWidget {
  const _LikeGrid({required this.likes, required this.onToggle});

  final Set<int> likes;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - AppSpace.s2) / 2;
          return Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (var i = 0; i < TravelOptions.likes.length; i++)
                SizedBox(
                  width: width,
                  height: 116,
                  child: _LikeCard(
                    label: TravelOptions.likes[i],
                    photo: TravelOptions.photo(i),
                    on: likes.contains(i),
                    onTap: () => onToggle(i),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LikeCard extends StatelessWidget {
  const _LikeCard({required this.label, required this.photo, required this.on, required this.onTap});

  final String label;
  final String photo;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: on,
      label: label,
      child: Material(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlaceImage(name: photo),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: AppOverlay.scrimShort,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 36, 14, AppSpace.s3),
                  child: Text(
                    label,
                    style: AppTypography.body.copyWith(color: AppColors.onPrimary),
                  ),
                ),
              ),
              if (on) ...[
                Positioned(
                  right: AppSpace.s3,
                  top: AppSpace.s3,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                    child: Icon(Icons.check, size: 18, color: AppColors.primary),
                  ),
                ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.primary, width: 4),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StyleButton extends StatelessWidget {
  const _StyleButton({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? AppColors.surfaceVariant : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: on ? BorderSide(color: AppColors.primary, width: 2) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMd.copyWith(
                fontWeight: FontWeight.w600,
                color: on ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.value, required this.onTap});

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final has = value.isNotEmpty;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                    Text(
                      has ? value : L10n.notChosen,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: has ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bảng chọn phương tiện yêu thích (`OVER.move73`). Chọn một trên cả hai nhóm (TASK-014 FR-T014-4).
class _MoveSheet extends StatefulWidget {
  const _MoveSheet({required this.selected, required this.onPick});

  final TransportMode? selected;
  final ValueChanged<TransportMode?> onPick;

  @override
  State<_MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends State<_MoveSheet> {
  late TransportMode? _current = widget.selected;

  void _toggle(TransportMode mode) {
    final next = _current == mode ? null : mode;
    setState(() => _current = next);
    widget.onPick(next);
  }

  Widget _group(String title, List<String> labels, List<TransportMode> modes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpace.s4),
          child: Text(title, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700)),
        ),
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s2,
          children: [
            for (var i = 0; i < modes.length; i++)
              // "Ô tô cá nhân" là cùng một giá trị ở hai nhóm nên sáng cùng lúc.
              AppChip(label: labels[i], selected: _current == modes[i], onPressed: () => _toggle(modes[i])),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(L10n.profileMove, style: AppTypography.titleMd)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          _group(TravelOptions.moveFarTitle, TravelOptions.moveFar, TransportMode.far),
          _group(TravelOptions.moveNearTitle, TravelOptions.moveNear, TransportMode.near),
          const SizedBox(height: AppSpace.s4),
          AppButton(label: L10n.done, block: true, onPressed: () => Navigator.pop(context)),
          if (_current != null)
            AppButton(
              label: L10n.profileClear,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () {
                widget.onPick(null);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}

/// Ô số tiền lớn có đơn vị (`cash57` + `mn57` của prototype).
class _BigField extends StatelessWidget {
  const _BigField({
    required this.controller,
    required this.unit,
    required this.hint,
    this.maxLength,
    this.onChanged,
    this.error,
  });

  final TextEditingController controller;
  final String unit;
  final String hint;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.right,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
                ],
                onChanged: onChanged,
                style: AppTypography.numeral.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: hint,
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  hintStyle: AppTypography.numeral.copyWith(color: AppColors.textMuted),
                ),
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            Text(unit, style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.s2),
            child: Text(
              error!,
              textAlign: TextAlign.center,
              style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

/// Bảng ngân sách thường dùng (`OVER.money73`).
class _MoneySheet extends StatefulWidget {
  const _MoneySheet({required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  State<_MoneySheet> createState() => _MoneySheetState();
}

class _MoneySheetState extends State<_MoneySheet> {
  late final _controller = TextEditingController(text: widget.value?.toString() ?? '');
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final n = int.tryParse(_controller.text);
    if (n == null || n <= 0) {
      setState(() => _error = L10n.profileMoneyInvalid);
      return;
    }
    widget.onChanged(n);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(L10n.profileMoney, style: AppTypography.titleMd)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          Text(L10n.profileMoneyFor, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpace.s3),
          _BigField(
            controller: _controller,
            unit: L10n.currencySuffix,
            hint: '0',
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            error: _error,
          ),
          Wrap(
            spacing: AppSpace.s2,
            runSpacing: AppSpace.s2,
            children: [
              for (final m in [1, 3, 5, 10, 20])
                AppChip(
                  label: L10n.millionShortcut(m),
                  selected: false,
                  onPressed: () => setState(() {
                    _controller.text = '${m * 1000000}';
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          AppButton(label: L10n.done, block: true, onPressed: _done),
          if (widget.value != null)
            AppButton(
              label: L10n.profileClear,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () {
                widget.onChanged(null);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}

/// Bảng tuổi (`OVER.age73`). Mức dưới 18 theo điều kiện lúc đăng ký.
class _AgeSheet extends StatefulWidget {
  const _AgeSheet({required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  State<_AgeSheet> createState() => _AgeSheetState();
}

class _AgeSheetState extends State<_AgeSheet> {
  late final _controller = TextEditingController(text: widget.value?.toString() ?? '');
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Ngoài 18–120 thì báo (AC-TK-07.2; Sang chốt giữ mức này 22/12, chờ OQ-06).
  void _done() {
    final n = int.tryParse(_controller.text);
    if (n == null || n < 18 || n > 120) {
      setState(() => _error = L10n.profileAgeInvalid);
      return;
    }
    widget.onChanged(n);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(L10n.profileAge, style: AppTypography.titleMd)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          _BigField(
            controller: _controller,
            unit: L10n.profileAgeUnit,
            hint: '0',
            maxLength: 3,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            error: _error,
          ),
          const SizedBox(height: AppSpace.s4),
          AppButton(label: L10n.done, block: true, onPressed: _done),
          if (widget.value != null)
            AppButton(
              label: L10n.profileClear,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () {
                widget.onChanged(null);
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}
