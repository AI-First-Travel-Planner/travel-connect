import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/tokens/app_colors.dart';
import '../../../../core/design_system/tokens/app_dimens.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/l10n/strings.dart';
import '../../../../core/result/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/my_profile.dart';
import '../../state/avatar_controller.dart';
import '../../state/my_profile_controller.dart';
import '../widgets/me_avatar.dart';
import 'photo_sheet.dart';

/// Chờ người dùng ngừng gõ bao lâu rồi mới hỏi máy chủ tên người dùng còn trống không (TASK-016 A5, suy luận).
const usernameCheckDelay = Duration(milliseconds: 400);

/// Tấm sửa hồ sơ (`OVER.edit36`, RD-36f): ảnh đại diện, tên hiển thị, tên người dùng, giới thiệu ngắn, công tắc
/// "Hồ sơ công khai" (TASK-167).
///
/// Lưu qua `PUT /community/me/profile` (TASK-016). Instagram, Facebook chưa có trong contract nên chưa có ô (Q1).
/// Ảnh đại diện đổi ngay bằng lời gọi riêng, không chờ nút Lưu (TASK-169).
/// Đóng tấm khi chưa lưu thì bản đang sửa còn giữ trong phiên, mở lại thấy tiếp (AC-10).
class EditSheet extends ConsumerStatefulWidget {
  const EditSheet({super.key, required this.profile, required this.onSaved});

  /// Hồ sơ đang có trên máy chủ.
  final MyProfile profile;

  /// Gọi sau khi máy chủ lưu xong và tấm đã đóng.
  final ValueChanged<MyProfile> onSaved;

  @override
  ConsumerState<EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends ConsumerState<EditSheet> {
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _bio;

  /// Vị trí người dùng đã chọn ở công tắc; `null` là chưa chạm, lấy theo hồ sơ đang có.
  ProfileVisibility? _chosenVisibility;

  ProfileVisibility get _visibility => _chosenVisibility ?? widget.profile.visibility;

  Timer? _checkTimer;

  /// Tăng mỗi lần gõ tên người dùng; kết quả kiểm của lần gõ cũ bị bỏ.
  int _checkSeq = 0;

  /// Tên (đã chuẩn hoá) máy chủ báo đã có người dùng, qua kiểm khi gõ hoặc `409` lúc lưu.
  String? _takenUsername;

  /// Ba ô của tấm, đúng tên field trong body `PUT` (community-api §2.1).
  static const _formFields = {'displayName', 'username', 'bio'};

  /// Câu lỗi theo ô từ `422` (`displayName`, `username`, `bio`); gõ lại ô đó thì bỏ.
  final Map<String, String> _fieldErrors = {};

  /// Lỗi lưu khác (mạng, máy chủ): hiện trong tấm, giữ chữ đang sửa.
  Failure? _saveFailure;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    final kept = ref.read(profileDraftProvider);
    final draft = kept != null && kept.belongsTo(profile.accountId) ? kept : null;
    _name = TextEditingController(text: draft?.displayName ?? profile.displayName ?? '');
    _username = TextEditingController(text: draft?.username ?? profile.username ?? '');
    _bio = TextEditingController(text: draft?.bio ?? profile.bio ?? '');
    _chosenVisibility = draft?.visibility;
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  String get _normalizedUsername => UsernameRule.normalize(_username.text);

  /// Câu dưới ô tên người dùng; rỗng là hợp lệ. Thứ tự như RD-36g: ký tự sai, tên đã có, rồi độ dài.
  String get _usernameError {
    final username = _normalizedUsername;
    switch (UsernameRule.check(username)) {
      case UsernameProblem.chars:
        return L10n.meUsernameChars;
      case UsernameProblem.tooShort:
        return L10n.meUsernameShort;
      case null:
        break;
    }
    if (username == _takenUsername) return L10n.meUsernameTaken;
    return _fieldErrors['username'] ?? '';
  }

  bool get _valid => _name.text.trim().isNotEmpty && _usernameError.isEmpty;

  void _edited(String field) {
    setState(() {
      _fieldErrors.remove(field);
      _saveFailure = null;
    });
    ref.read(profileDraftProvider.notifier).keep(ProfileDraft(
          accountId: widget.profile.accountId,
          displayName: _name.text,
          username: _username.text,
          bio: _bio.text,
          visibility: _chosenVisibility,
        ));
  }

  void _visibilityChanged(bool isPublic) {
    if (_saving) return;
    _chosenVisibility = isPublic ? ProfileVisibility.public : ProfileVisibility.private;
    _edited('profileVisibility');
  }

  void _usernameChanged() {
    _edited('username');
    _checkTimer?.cancel();
    final seq = ++_checkSeq;
    final username = _normalizedUsername;
    // Định dạng sai hoặc tên đang dùng của mình: không cần hỏi máy chủ.
    if (UsernameRule.check(username) != null || username == widget.profile.username) return;
    _checkTimer = Timer(usernameCheckDelay, () async {
      final result = await ref.read(myProfileControllerProvider.notifier).checkUsername(username);
      if (!mounted || seq != _checkSeq) return;
      // Kiểm lỗi (mạng, 422) thì không khoá Lưu: máy chủ vẫn chặn trùng bằng 409 khi lưu.
      if (result case Ok(value: false)) setState(() => _takenUsername = username);
    });
  }

  /// Đang lưu thì không mở tấm chọn: lưu xong tấm này tự đóng, lúc đó nó phải là tấm trên cùng.
  Future<void> _pickPhoto() async {
    if (!_saving) await showPhotoSheet(context, ref);
  }

  Future<void> _save() async {
    if (_saving || !_valid) return;
    _checkTimer?.cancel();
    // Luôn gửi giá trị đang hiện: thứ người dùng thấy lúc bấm Lưu là thứ được lưu (TASK-167 §6).
    final edit = ProfileEdit.fromInput(
      displayName: _name.text,
      username: _username.text,
      bio: _bio.text,
      visibility: _visibility,
    );
    setState(() {
      _saving = true;
      _saveFailure = null;
    });
    final result = await ref.read(myProfileControllerProvider.notifier).save(edit);
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        Navigator.pop(context);
        widget.onSaved(value);
      case Err(:final failure):
        setState(() {
          _saving = false;
          if (failure is ApiFailure && failure.code == 'COMMUNITY_USERNAME_TAKEN') {
            _takenUsername = edit.username;
          } else if (failure is ApiFailure && failure.fieldErrors.any((e) => _formFields.contains(e.field))) {
            for (final error in failure.fieldErrors) {
              if (_formFields.contains(error.field)) _fieldErrors[error.field] = error.messageVi;
            }
          } else {
            // Kể cả 422 chỉ có ô ngoài ba ô của tấm: báo lỗi chung, không để người dùng không thấy gì.
            _saveFailure = failure;
          }
        });
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Text(
          text,
          style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
      );

  Widget _errorLine(String? text) {
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 6),
      child: Text(
        text,
        style: AppTypography.bodySm.copyWith(color: AppColors.error, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    int? maxLength,
    String? prefix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                if (prefix != null)
                  Text(
                    prefix,
                    style: AppTypography.bodyLg.copyWith(color: AppColors.textSecondary),
                  ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    maxLength: maxLength,
                    onChanged: onChanged,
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
    final saveFailure = _saveFailure;
    final avatar = ref.watch(avatarControllerProvider);
    final photo = ref.watch(myProfileControllerProvider).value?.avatar;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, AppSpace.s2, 20, 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(L10n.meEditTitle, style: AppTypography.titleMd),
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpace.s2),
                child: MeAvatar(
                  imageUrl: photo?.url,
                  working: avatar is AvatarWorking ? avatar : null,
                  onTap: avatarTap(ref, avatar, _pickPhoto),
                ),
              ),
            ),
            AvatarStatusLine(onPickOther: _pickPhoto, inSheet: true),
            _field(
              label: L10n.meDisplayName,
              controller: _name,
              maxLength: 50,
              onChanged: (_) => _edited('displayName'),
            ),
            _errorLine(_fieldErrors['displayName']),
            _field(
              label: L10n.meUsername,
              controller: _username,
              maxLength: UsernameRule.maxLength,
              prefix: '@',
              onChanged: (_) => _usernameChanged(),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 6),
              child: Text(
                error.isEmpty ? L10n.meUsernameTip : error,
                style: AppTypography.bodySm.copyWith(
                  color: error.isEmpty ? AppColors.textSecondary : AppColors.error,
                  fontWeight: error.isEmpty ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(L10n.meBio),
                  TextField(
                    controller: _bio,
                    maxLength: 280,
                    maxLines: 2,
                    onChanged: (_) => _edited('bio'),
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: L10n.meBioHint,
                      filled: true,
                      fillColor: AppColors.surfaceVariant,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  _errorLine(_fieldErrors['bio']),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s4),
              child: MergeSemantics(
                child: Material(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  clipBehavior: Clip.antiAlias,
                  child: AppSwitchRow(
                    title: context.l10n.meProfilePublicTitle,
                    subtitle: _visibility == ProfileVisibility.public
                        ? context.l10n.meProfilePublicOn
                        : context.l10n.meProfilePublicOff,
                    value: _visibility == ProfileVisibility.public,
                    onChanged: _visibilityChanged,
                  ),
                ),
              ),
            ),
            if (saveFailure != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s3),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    saveFailure is OfflineFailure ? context.l10n.stateOfflineMessage : context.l10n.stateErrorMessage,
                    style: AppTypography.bodySm.copyWith(color: AppColors.error, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s3),
              child: AppButton(
                label: L10n.save,
                block: true,
                busy: _saving,
                onPressed: _valid ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
