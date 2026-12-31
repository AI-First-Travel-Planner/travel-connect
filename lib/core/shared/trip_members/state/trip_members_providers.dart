import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/trip_members_repository.dart';

// Mặc định ném lỗi: quên gắn ở `data_overrides.dart` là biết ngay.
final tripMembersRepositoryProvider =
    Provider<TripMembersRepository>((ref) => throw UnimplementedError('tripMembersRepositoryProvider'));
