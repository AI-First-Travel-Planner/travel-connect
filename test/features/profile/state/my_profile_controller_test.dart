// TASK-016: state hồ sơ của mình (AC-01, AC-04, AC-08, AC-10) chạy trên repository giả.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/features/profile/data/fake_profile_repository.dart';
import 'package:travel_connect/features/profile/domain/my_profile.dart';
import 'package:travel_connect/features/profile/state/my_profile_controller.dart';

void main() {
  late FakeProfileRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakeProfileRepository();
    container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(repo)],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
  });

  Future<MyProfile> load() {
    final sub = container.listen(myProfileControllerProvider, (_, _) {});
    addTearDown(sub.close);
    return container.read(myProfileControllerProvider.future);
  }

  test('đọc hồ sơ từ repository', () async {
    final profile = await load();

    expect(profile.displayName, 'Hoài An');
    expect(profile.username, 'hoaian');
    expect(repo.fetchCount, 1);
  });

  test('đọc lỗi thì state là lỗi mang Failure; retry đọc lại', () async {
    repo.fetchFailure = const OfflineFailure();
    final sub = container.listen(myProfileControllerProvider, (_, _) {});
    addTearDown(sub.close);
    await expectLater(container.read(myProfileControllerProvider.future), throwsA(isA<OfflineFailure>()));

    repo.fetchFailure = null;
    container.read(myProfileControllerProvider.notifier).retry();
    final profile = await container.read(myProfileControllerProvider.future);

    expect(profile.username, 'hoaian');
    expect(repo.fetchCount, 2);
  });

  test('lưu thành công thì state là hồ sơ máy chủ trả về và bản nháp bị xoá', () async {
    await load();
    container.read(profileDraftProvider.notifier).keep(
          const ProfileDraft(accountId: FakeProfileRepository.demoAccountId, displayName: 'An', username: 'an_le', bio: ''),
        );

    final result = await container
        .read(myProfileControllerProvider.notifier)
        .save(const ProfileEdit(displayName: 'An', username: 'an_le'));

    expect(result, isA<Ok<MyProfile>>());
    expect(container.read(myProfileControllerProvider).value?.username, 'an_le');
    expect(container.read(profileDraftProvider), isNull);
    expect(repo.saved.single.username, 'an_le');
  });

  test('lưu lỗi 409 thì giữ hồ sơ cũ và giữ bản nháp', () async {
    await load();
    const draft = ProfileDraft(
      accountId: FakeProfileRepository.demoAccountId,
      displayName: 'An',
      username: 'minhanh',
      bio: '',
    );
    container.read(profileDraftProvider.notifier).keep(draft);

    final result = await container
        .read(myProfileControllerProvider.notifier)
        .save(const ProfileEdit(displayName: 'An', username: 'minhanh'));

    expect(((result as Err).failure as ApiFailure).code, 'COMMUNITY_USERNAME_TAKEN');
    expect(container.read(myProfileControllerProvider).value?.username, 'hoaian');
    expect(container.read(profileDraftProvider), draft);
  });

  test('bản nháp chỉ dùng cho đúng tài khoản', () {
    const draft = ProfileDraft(accountId: 'a', displayName: 'An', username: 'an_le', bio: '');

    expect(draft.belongsTo('a'), isTrue);
    expect(draft.belongsTo('b'), isFalse);
  });

  test('TC-T167-15 · bản đang sửa mang visibility: phân biệt được, giữ khi lưu lỗi, xoá khi lưu xong', () async {
    await load();
    const draft = ProfileDraft(
      accountId: FakeProfileRepository.demoAccountId,
      displayName: 'An',
      username: 'an_le',
      bio: '',
      visibility: ProfileVisibility.public,
    );
    const untouched =
        ProfileDraft(accountId: FakeProfileRepository.demoAccountId, displayName: 'An', username: 'an_le', bio: '');
    expect(draft, isNot(untouched));
    expect(
      draft,
      isNot(const ProfileDraft(
        accountId: FakeProfileRepository.demoAccountId,
        displayName: 'An',
        username: 'an_le',
        bio: '',
        visibility: ProfileVisibility.private,
      )),
    );

    container.read(profileDraftProvider.notifier).keep(draft);
    const edit = ProfileEdit(displayName: 'An', username: 'an_le', visibility: ProfileVisibility.public);
    repo.saveFailure = const OfflineFailure();
    await container.read(myProfileControllerProvider.notifier).save(edit);
    expect(container.read(profileDraftProvider)?.visibility, ProfileVisibility.public);

    repo.saveFailure = null;
    await container.read(myProfileControllerProvider.notifier).save(edit);
    expect(container.read(profileDraftProvider), isNull);
    expect(container.read(myProfileControllerProvider).value?.visibility, ProfileVisibility.public);
  });

  test('kiểm tên người dùng đi qua repository', () async {
    await load();
    final notifier = container.read(myProfileControllerProvider.notifier);

    expect(((await notifier.checkUsername('minhanh')) as Ok<bool>).value, isFalse);
    expect(((await notifier.checkUsername('an_le')) as Ok<bool>).value, isTrue);
    expect(repo.checked, ['minhanh', 'an_le']);
  });

  group('UsernameRule', () {
    test('chuẩn hoá: cắt khoảng trắng, chữ thường', () {
      expect(UsernameRule.normalize('  Binh_NG '), 'binh_ng');
    });

    test('ký tự sai báo trước, rồi mới tới độ dài', () {
      expect(UsernameRule.check('minh anh'), UsernameProblem.chars);
      expect(UsernameRule.check('hoài'), UsernameProblem.chars);
      expect(UsernameRule.check('a-b'), UsernameProblem.chars);
      expect(UsernameRule.check('ab'), UsernameProblem.tooShort);
      expect(UsernameRule.check('an_2'), isNull);
    });
  });
}
