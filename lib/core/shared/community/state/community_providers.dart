import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/community_navigator.dart';
import '../domain/community_repository.dart';

/// Đổi mỗi khi hết phiên đăng nhập. Cổng dữ liệu và trạng thái cộng đồng nghe theo để người sau không thấy lượt thích,
/// ẩn, chặn của người trước. App làm mới ở chỗ kết thúc phiên.
final communitySessionProvider = Provider<Object>((ref) => Object());

// Mặc định ném lỗi: quên gắn ở `data_overrides.dart` là biết ngay.
final feedRepositoryProvider = Provider<FeedRepository>((ref) => throw UnimplementedError('feedRepositoryProvider'));
final peopleRepositoryProvider = Provider<PeopleRepository>((ref) => throw UnimplementedError('peopleRepositoryProvider'));
final commentRepositoryProvider =
    Provider<CommentRepository>((ref) => throw UnimplementedError('commentRepositoryProvider'));
final safetyRepositoryProvider = Provider<SafetyRepository>((ref) => throw UnimplementedError('safetyRepositoryProvider'));
final sharedTripRepositoryProvider =
    Provider<SharedTripRepository>((ref) => throw UnimplementedError('sharedTripRepositoryProvider'));

final communityNavigatorProvider = Provider<CommunityNavigator>((ref) => throw UnimplementedError('communityNavigatorProvider'));
