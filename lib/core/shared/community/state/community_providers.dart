import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/community_navigator.dart';
import '../domain/community_repository.dart';

// Mặc định ném lỗi: quên gắn ở `data_overrides.dart` là biết ngay.
final feedRepositoryProvider = Provider<FeedRepository>((ref) => throw UnimplementedError('feedRepositoryProvider'));
final peopleRepositoryProvider = Provider<PeopleRepository>((ref) => throw UnimplementedError('peopleRepositoryProvider'));
final sharedTripRepositoryProvider =
    Provider<SharedTripRepository>((ref) => throw UnimplementedError('sharedTripRepositoryProvider'));

final communityNavigatorProvider = Provider<CommunityNavigator>((ref) => throw UnimplementedError('communityNavigatorProvider'));
