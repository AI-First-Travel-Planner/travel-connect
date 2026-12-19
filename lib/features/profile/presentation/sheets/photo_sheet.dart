import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../widgets/me_avatar.dart';

/// Tấm chọn ảnh đại diện (`OVER.pic36`): hình mặc định và các ảnh trong máy.
class PhotoSheet extends StatelessWidget {
  const PhotoSheet({super.key, required this.current, required this.onPick});

  final String? current;
  final ValueChanged<String?> onPick;

  static const _roll = [
    'danang',
    'hoianst',
    'mykhe',
    'hue',
    'vungtau',
    'dalat',
    'sontra',
    'baisau',
    'haidang',
    'miquang',
    'cham',
    'hoian',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(L10n.mePhotoTitle, style: AppTypography.titleMd)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 430),
              child: GridView.builder(
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: _roll.length + 1,
                itemBuilder: (_, i) {
                  final photo = i == 0 ? null : _roll[i - 1];
                  return PhotoChoice(
                    label: i == 0 ? L10n.mePhotoDefault : L10n.mePhotoN(i),
                    selected: photo == current,
                    photo: photo,
                    onTap: () {
                      onPick(photo);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
