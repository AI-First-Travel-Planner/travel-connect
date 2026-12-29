import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../data/expense_models.dart';
import '../rd22/rd22_widgets.dart';
import 'rd54_camera_screen.dart';
import 'rd54_read_screen.dart';
import 'rd54_widgets.dart';

class Rd54PickResult {
  const Rd54PickResult(this.image, {this.scan});

  final int image;
  final Rd54ScanResult? scan;
}

class Rd54Flow {
  static Future<Rd54PickResult?> pick(
    BuildContext context, {
    required bool read,
    Rd22Draft? draft,
    String originalSignature = '',
  }) async {
    return showAppSheet<Rd54PickResult>(
      context: context,
      child: _Rd54Picker(read: read),
    );
  }

  static Future<Rd54PickResult?> capture(
    BuildContext context, {
    required bool read,
  }) async {
    final picked = await Navigator.of(context).push<Rd54PickResult>(
      MaterialPageRoute<Rd54PickResult>(
        builder: (_) => Rd54CameraScreen(
          onSnap: () => Navigator.pop(context, const Rd54PickResult(1)),
          onPick: () => Navigator.pop(context, const Rd54PickResult(0)),
          onClose: () => Navigator.pop(context),
        ),
      ),
    );
    if (!context.mounted || picked == null || picked.image == 0) return null;
    if (!read) return picked;
    return _read(context, picked.image);
  }

  static Future<Rd54PickResult?> _read(BuildContext context, int image) {
    return Navigator.of(context).push<Rd54PickResult>(
      MaterialPageRoute<Rd54PickResult>(
        builder: (_) => Rd54ReadScreen(
          image: image,
          onDone: () {
            final scan = Rd22Catalog.scanOf(image);
            Navigator.pop(context, Rd54PickResult(image, scan: scan));
          },
          onCancel: () => Navigator.pop(context),
        ),
      ),
    );
  }

  static Future<Rd54PickResult?> readImage(BuildContext context, int image) {
    return _read(context, image);
  }

  static Widget noBillView({
    required VoidCallback onPickOther,
    required VoidCallback onManual,
  }) =>
      Rd54NoBillView(onPickOther: onPickOther, onManual: onManual);

  static Future<void> showImagePreview(BuildContext context, int image, VoidCallback onRemove) {
    return showAppSheet<void>(
      context: context,
      child: Rd22Widgets.sheet(
        context: context,
        title: L10n.rd54ReceiptImage,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Rd54Widgets.receiptThumb(image, height: 400, large: true),
            const SizedBox(height: AppSpace.s3),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onRemove();
                    },
                    child: Text(L10n.rd22RemoveImage, style: AppTypography.bodyMd.copyWith(color: AppColors.error)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Rd54Picker extends StatelessWidget {
  const _Rd54Picker({required this.read});

  final bool read;

  @override
  Widget build(BuildContext context) {
    return Rd22Widgets.sheet(
      context: context,
      title: L10n.rd54PickTitle,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisExtent: 132,
          crossAxisSpacing: AppSpace.s2,
          mainAxisSpacing: AppSpace.s2,
        ),
        itemCount: Rd22Catalog.shotCount + 1,
        itemBuilder: (_, index) {
          if (index == 0) {
            return Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                onTap: () async {
                  final result = await Rd54Flow.capture(context, read: read);
                  if (context.mounted && result != null) Navigator.pop(context, result);
                },
                child: Center(
                  child: Icon(Icons.camera_alt_outlined, size: 34, color: AppColors.onPrimary),
                ),
              ),
            );
          }
          final image = index;
          return Material(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () async {
                final scan = read ? Rd22Catalog.scanOf(image) : null;
                if (!read) {
                  if (context.mounted) Navigator.pop(context, Rd54PickResult(image));
                  return;
                }
                if (scan == null) {
                  final noBill = await Navigator.of(context).push<Rd54PickResult>(
                    MaterialPageRoute<Rd54PickResult>(
                      builder: (_) => Rd54NoBillView(
                        onPickOther: () => Navigator.pop(context, const Rd54PickResult(0)),
                        onManual: () => Navigator.pop(context, Rd54PickResult(image)),
                      ),
                    ),
                  );
                  if (context.mounted && noBill != null && noBill.image != 0) {
                    Navigator.pop(context, noBill);
                  }
                  return;
                }
                final result = await Rd54Flow.readImage(context, image);
                if (context.mounted && result != null) Navigator.pop(context, result);
              },
              child: Rd54Widgets.receiptThumb(image),
            ),
          );
        },
      ),
    );
  }
}
