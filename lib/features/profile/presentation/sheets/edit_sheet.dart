import 'package:flutter/material.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/models/me_profile.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../widgets/me_avatar.dart';
import 'photo_sheet.dart';

/// Tấm sửa hồ sơ (`OVER.edit36`): ảnh đại diện, tên hiển thị, tên người dùng,
/// giới thiệu ngắn, Instagram, Facebook.
class EditSheet extends StatefulWidget {
  const EditSheet({super.key, required this.profile, required this.onSave});

  final MeProfile profile;
  final ValueChanged<MeProfile> onSave;

  @override
  State<EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<EditSheet> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _username = TextEditingController(text: widget.profile.username);
  late final _bio = TextEditingController(text: widget.profile.bio);
  late final _instagram = TextEditingController(text: widget.profile.instagram);
  late final _facebook = TextEditingController(text: widget.profile.facebook);
  late String? _photo = widget.profile.photo;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    _instagram.dispose();
    _facebook.dispose();
    super.dispose();
  }

  String get _usernameError {
    final u = _username.text.trim();
    // Thứ tự như `bad36` của prototype: ký tự sai, rồi tên đã có người dùng,
    // rồi mới tới độ dài tối thiểu.
    if (!RegExp(r'^\w*$').hasMatch(u)) return L10n.meUsernameChars;
    if (MeProfile.usedUsernames.contains(u.toLowerCase())) {
      return L10n.meUsernameTaken;
    }
    if (u.length < 3) return L10n.meUsernameShort;
    return '';
  }

  bool get _ok => _name.text.trim().isNotEmpty && _usernameError.isEmpty;

  Future<void> _pickPhoto() async {
    await showAppSheet<void>(
      context: context,
      child: PhotoSheet(
        current: _photo,
        onPick: (p) {
          if (mounted) setState(() => _photo = p);
        },
      ),
    );
  }

  void _save() {
    final profile = widget.profile
      ..name = _name.text.trim()
      ..username = _username.text.trim()
      ..bio = _bio.text.trim()
      ..instagram = MeProfile.nick(_instagram.text)
      ..facebook = MeProfile.nick(_facebook.text)
      ..photo = _photo;
    widget.onSave(profile);
    Navigator.pop(context);
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    int? maxLength,
    String? prefix,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              label,
              style: AppTypography.bodySm.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                if (prefix != null)
                  Text(
                    prefix,
                    style: AppTypography.bodyLg.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (icon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpace.s2),
                    child: Icon(icon, size: 22, color: AppColors.textSecondary),
                  ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    maxLength: maxLength,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = _usernameError;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(L10n.meEditTitle, style: AppTypography.titleMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.s2),
                    child: MeAvatar(photo: _photo, onTap: _pickPhoto),
                  ),
                ),
                _field(
                  label: L10n.meDisplayName,
                  controller: _name,
                  maxLength: 50,
                ),
                _field(
                  label: L10n.meUsername,
                  controller: _username,
                  maxLength: 30,
                  prefix: '@',
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 6),
                  child: Text(
                    error.isEmpty ? L10n.meUsernameTip : error,
                    style: AppTypography.bodySm.copyWith(
                      color: error.isEmpty
                          ? AppColors.textSecondary
                          : AppColors.error,
                      fontWeight: error.isEmpty
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.s3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 6),
                        child: Text(
                          L10n.meBio,
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      TextField(
                        controller: _bio,
                        maxLength: 280,
                        maxLines: 2,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: L10n.meBioHint,
                          filled: true,
                          fillColor: AppColors.surfaceVariant,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _field(
                  label: L10n.meInstagram,
                  controller: _instagram,
                  maxLength: 60,
                  icon: Icons.camera_alt_outlined,
                ),
                _field(
                  label: L10n.meFacebook,
                  controller: _facebook,
                  maxLength: 60,
                  icon: Icons.facebook,
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s3),
              child: AppButton(
                label: L10n.save,
                block: true,
                onPressed: _ok ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
