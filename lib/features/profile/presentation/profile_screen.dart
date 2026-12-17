import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/app_state.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_dimens.dart';
import '../../../core/design_system/tokens/app_overlay.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/models/travel_profile.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/place_image.dart';

/// Hồ sơ du lịch (RD-73): sở thích, phong cách, phương tiện, ngân sách thường
/// dùng và tuổi. Mọi mục bỏ trống được; chuyến mới không chọn riêng thì dùng
/// hồ sơ. Prototype: `spikes/design/man-73.js` (`SCREEN.profile`).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TravelProfile _stored;
  late final TravelProfile _saved;
  late final TravelProfile _edit;

  @override
  void initState() {
    super.initState();
    _stored = AppScope.read(context).profile;
    _saved = _stored.copy();
    _edit = _stored.copy();
  }

  bool get _dirty => !_edit.sameAs(_saved);

  void _refresh() => setState(() {});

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

  void _save() {
    _stored.setFrom(_edit);
    _saved.setFrom(_edit);
    AppScope.read(context).saveProfile(_edit);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(L10n.profileSaved)));
  }

  void _wipe(void Function() clear) => setState(clear);

  Future<void> _openMove() => showAppSheet<void>(
        context: context,
        child: _MoveSheet(edit: _edit, onChanged: _refresh),
      );

  Future<void> _openMoney() => showAppSheet<void>(
        context: context,
        child: _MoneySheet(edit: _edit, onChanged: _refresh),
      );

  Future<void> _openAge() => showAppSheet<void>(
        context: context,
        child: _AgeSheet(edit: _edit, onChanged: _refresh),
      );

  @override
  Widget build(BuildContext context) {
    final moveNames = TravelOptions.moveNames(_edit.far, _edit.near);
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
                child: ListView(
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
                      onClear: _edit.likes.isEmpty
                          ? null
                          : () => _wipe(() {
                                _edit.likes.clear();
                              }),
                    ),
                    _LikeGrid(
                      likes: _edit.likes,
                      onToggle: (i) => setState(() {
                        if (!_edit.likes.remove(i)) _edit.likes.add(i);
                      }),
                    ),
                    _SectionHead(
                      title: L10n.profileStyle,
                      onClear: _edit.style == null ? null : () => _wipe(() => _edit.style = null),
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
                                on: _edit.style == i,
                                onTap: () => setState(() => _edit.style = _edit.style == i ? null : i),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const _SectionTitle(title: L10n.profileOther),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s2),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppShadows.card,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _InfoRow(
                              icon: Icons.directions_bus_outlined,
                              title: L10n.profileMove,
                              value: _some(moveNames),
                              onTap: _openMove,
                            ),
                            _InfoRow(
                              icon: Icons.payments_outlined,
                              title: L10n.profileMoney,
                              value: _edit.money == null ? '' : money(_edit.money!),
                              onTap: _openMoney,
                            ),
                            _InfoRow(
                              icon: Icons.person_outline,
                              title: L10n.profileAge,
                              value: _edit.age == null ? '' : L10n.profileAgeValue(_edit.age!),
                              onTap: _openAge,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: SafeArea(
                  top: false,
                  child: AppButton(
                    label: L10n.profileSave,
                    block: true,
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

  /// Hai mục đầu, còn lại gộp thành "và N mục khác" (prototype `some73`).
  static String _some(List<String> names) {
    if (names.isEmpty) return '';
    final head = names.take(2).join(', ');
    return names.length > 2 ? '$head ${L10n.moreItems(names.length - 2)}' : head;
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
        borderRadius: BorderRadius.circular(22),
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
                    decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                    child: const Icon(Icons.check, size: 18, color: AppColors.primary),
                  ),
                ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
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
          borderRadius: BorderRadius.circular(20),
          side: on ? const BorderSide(color: AppColors.primary, width: 2) : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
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
              const Icon(Icons.chevron_right, size: 16, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bảng chọn phương tiện yêu thích (`OVER.move73`).
class _MoveSheet extends StatefulWidget {
  const _MoveSheet({required this.edit, required this.onChanged});

  final TravelProfile edit;
  final VoidCallback onChanged;

  @override
  State<_MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends State<_MoveSheet> {
  void _toggle(Set<int> set, int i) {
    setState(() {
      if (!set.remove(i)) set.add(i);
    });
    widget.onChanged();
  }

  Widget _group(String title, List<String> values, Set<int> set) {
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
            for (var i = 0; i < values.length; i++)
              AppChip(label: values[i], selected: set.contains(i), onPressed: () => _toggle(set, i)),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final any = widget.edit.far.isNotEmpty || widget.edit.near.isNotEmpty;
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
          _group(TravelOptions.moveFarTitle, TravelOptions.moveFar, widget.edit.far),
          _group(TravelOptions.moveNearTitle, TravelOptions.moveNear, widget.edit.near),
          const SizedBox(height: AppSpace.s4),
          AppButton(label: L10n.done, block: true, onPressed: () => Navigator.pop(context)),
          if (any)
            AppButton(
              label: L10n.profileClear,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () {
                setState(() {
                  widget.edit.far.clear();
                  widget.edit.near.clear();
                });
                widget.onChanged();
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
  const _MoneySheet({required this.edit, required this.onChanged});

  final TravelProfile edit;
  final VoidCallback onChanged;

  @override
  State<_MoneySheet> createState() => _MoneySheetState();
}

class _MoneySheetState extends State<_MoneySheet> {
  late final _controller = TextEditingController(text: widget.edit.money?.toString() ?? '');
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
    widget.edit.money = n;
    widget.onChanged();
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
          if (widget.edit.money != null)
            AppButton(
              label: L10n.profileClear,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () {
                widget.edit.money = null;
                widget.onChanged();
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
  const _AgeSheet({required this.edit, required this.onChanged});

  final TravelProfile edit;
  final VoidCallback onChanged;

  @override
  State<_AgeSheet> createState() => _AgeSheetState();
}

class _AgeSheetState extends State<_AgeSheet> {
  late final _controller = TextEditingController(text: widget.edit.age?.toString() ?? '');
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final n = int.tryParse(_controller.text);
    if (n == null || n < 18 || n > 120) {
      setState(() => _error = L10n.profileAgeInvalid);
      return;
    }
    widget.edit.age = n;
    widget.onChanged();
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
          if (widget.edit.age != null)
            AppButton(
              label: L10n.profileClear,
              variant: AppButtonVariant.text,
              block: true,
              onPressed: () {
                widget.edit.age = null;
                widget.onChanged();
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}
