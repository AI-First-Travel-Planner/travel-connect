import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_icons.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/shared/community/presentation/community_widgets.dart';
import '../../../../core/shared/saved/domain/saved_models.dart';
import '../../../../core/shared/saved/state/saved_controller.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/place_detail.dart';
import 'place_info_table.dart';

/// Ghi chú tối đa theo contract §2.10 và Backend `NOTE_MAX` (TASK-148 §11 A1; page spec còn ghi 300).
const int savedNoteMaxLength = 200;

/// Việc tấm đã làm xong, để RD-06 báo và Hoàn tác bằng `ref` của màn (tấm đóng thì `ref` của tấm không còn).
sealed class SavePlaceOutcome {
  const SavePlaceOutcome();
}

/// Nơi chưa lưu, vừa lưu.
final class PlaceSaved extends SavePlaceOutcome {
  const PlaceSaved();
}

/// Nơi đã lưu, vừa thay ghi chú: không có Hoàn tác (FR-T148-5).
final class PlaceNoteUpdated extends SavePlaceOutcome {
  const PlaceNoteUpdated();
}

/// Vừa bỏ lưu; Hoàn tác gửi lại [previousNote].
final class PlaceUnsaved extends SavePlaceOutcome {
  const PlaceUnsaved(this.previousNote);
  final String? previousNote;
}

/// Phần `Place` để lưu vào danh sách dùng chung; chữ theo enum của `place-api.md` §3.1.
SavedPlace savedPlaceOf(PlaceInfo place) => SavedPlace(
      id: place.id,
      type: place.kind.wire,
      name: place.name,
      address: place.address,
      category: switch (place.category) {
        PlaceCategory.beach => 'beach',
        PlaceCategory.museum => 'museum',
        PlaceCategory.templeChurch => 'temple_church',
        PlaceCategory.parkNature => 'park_nature',
        PlaceCategory.marketShopping => 'market_shopping',
        PlaceCategory.bridge => 'bridge',
        PlaceCategory.entertainment => 'entertainment',
        PlaceCategory.landmark => 'landmark',
        null => null,
      },
      diningCategory: switch (place.diningCategory) {
        DiningCategory.restaurant => 'restaurant',
        DiningCategory.cafe => 'cafe',
        DiningCategory.streetFood => 'street_food',
        DiningCategory.seafood => 'seafood',
        DiningCategory.dessertDrinks => 'dessert_drinks',
        DiningCategory.bar => 'bar',
        null => null,
      },
      savedAt: DateTime.now().toUtc(),
    );

/// Tấm "Lưu hoặc thêm" (RD-06h, FR-T148-5). Dòng "Thêm vào chuyến đi" để phiếu thêm vào chuyến (TASK-114 §11 Q1).
/// Xong thì đóng và trả [SavePlaceOutcome]; lỗi thì tấm vẫn mở, giữ chữ đã gõ.
class SavePlaceSheet extends ConsumerStatefulWidget {
  const SavePlaceSheet({super.key, required this.place});

  final PlaceInfo place;

  @override
  ConsumerState<SavePlaceSheet> createState() => _SavePlaceSheetState();
}

class _SavePlaceSheetState extends ConsumerState<SavePlaceSheet> {
  final _note = TextEditingController();
  bool _prefilled = false;

  /// Người dùng đã gõ vào ô: điền sẵn tới muộn cũng không ghi đè.
  bool _edited = false;
  bool _sending = false;

  /// Dòng hành động lúc chạm, giữ nguyên trong lúc gửi: lưu đổi ngay danh sách, không để dòng lật sang "Đã lưu".
  bool _sendingKeep = false;
  String? _noteError;

  @override
  void initState() {
    super.initState();
    // Điền sẵn ghi chú đã lưu một lần, khi biết trạng thái lưu; người đã gõ thì giữ chữ người gõ.
    ref.listenManual(savedPlacesProvider, (_, next) {
      if (_prefilled || !next.hasValue) return;
      _prefilled = true;
      if (!_edited) _note.text = next.requireValue.of(widget.place.id)?.note ?? '';
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit(SavedPlaces saved) async {
    if (_sending) return;
    final existing = saved.of(widget.place.id);
    final keep = existing != null && trimNote(_note.text) == existing.note;
    setState(() {
      _sending = true;
      _sendingKeep = keep;
      _noteError = null;
    });
    final notifier = ref.read(savedPlacesProvider.notifier);
    final failure = keep
        ? await notifier.remove(widget.place.id)
        : await notifier.save(savedPlaceOf(widget.place), note: _note.text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (failure == null) {
      Navigator.of(context).pop<SavePlaceOutcome>(switch (existing) {
        null => const PlaceSaved(),
        final old when keep => PlaceUnsaved(old.note),
        _ => const PlaceNoteUpdated(),
      });
      return;
    }
    if (failure case ApiFailure(:final fieldErrors) when fieldErrors.any((e) => e.field == 'note')) {
      setState(() => _noteError = fieldErrors.firstWhere((e) => e.field == 'note').messageVi);
      return;
    }
    showCommunitySnack(context, communityFailureText(context, failure));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = widget.place;
    final saved = ref.watch(savedPlacesProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSize.layoutGutter, AppSpace.s2, AppSize.layoutGutter, AppSpace.s4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l10n.placeSaveSheetTitle,
                      style: AppTypography.titleMd.copyWith(color: AppColors.textPrimary)),
                ),
                AppIconButton(icon: AppIcons.x, label: l10n.communityClose, onPressed: () => Navigator.of(context).pop()),
              ],
            ),
            const SizedBox(height: AppSpace.s2),
            Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(placeKindIcon(place), color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(place.name, style: AppTypography.label.copyWith(color: AppColors.textPrimary)),
                      Text(
                        place.address ?? l10n.placeDetailAddressUnknown,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.s3),
            Semantics(
              label: l10n.placeSaveNoteLabel,
              textField: true,
              child: TextField(
                controller: _note,
                maxLength: savedNoteMaxLength,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) {
                  _edited = true;
                  if (_noteError != null) setState(() => _noteError = null);
                },
                decoration: InputDecoration(hintText: l10n.placeSaveNoteHint, errorText: _noteError),
              ),
            ),
            const SizedBox(height: AppSpace.s2),
            switch (saved) {
              AsyncData(:final value) => ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _note,
                  builder: (_, text, _) {
                    final existing = value.of(place.id);
                    final keep = _sending ? _sendingKeep : existing != null && trimNote(text.text) == existing.note;
                    final busy = _sending || value.isBusy(place.id);
                    return _ActionRow(
                      icon: keep ? AppIcons.bookmarkSimpleFill : AppIcons.bookmarkSimple,
                      title: keep ? l10n.placeSavedAction : l10n.placeSaveAction,
                      subtitle: keep ? l10n.placeSavedActionHint : l10n.placeSaveActionHint,
                      busy: busy,
                      onTap: busy ? null : () => _submit(value),
                    );
                  },
                ),
              AsyncError() when !saved.isLoading => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.placeSaveStatusFailed,
                        style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
                    AppButton(
                      label: l10n.stateRetry,
                      variant: AppButtonVariant.text,
                      onPressed: () => ref.invalidate(savedPlacesProvider),
                    ),
                  ],
                ),
              _ => _ActionRow(
                  icon: AppIcons.bookmarkSimple,
                  title: l10n.placeSaveAction,
                  subtitle: l10n.placeSaveActionHint,
                  busy: true,
                  onTap: null,
                ),
            },
          ],
        ),
      ),
    );
  }
}

/// Dòng hành động (`.us10`): icon, tên, dòng phụ; đang gửi thì vòng xoay thay mũi tên.
class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.busy,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
            child: Row(
              children: [
                ExcludeSemantics(child: Icon(icon, color: AppColors.primary)),
                const SizedBox(width: AppSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.label.copyWith(color: AppColors.textPrimary)),
                      Text(subtitle, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (busy)
                  const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                else
                  ExcludeSemantics(child: Icon(AppIcons.caretRight, color: AppColors.textMuted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
