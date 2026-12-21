import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/shared/trip_list/data/dto/trip_manage_dto.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FixtureLoader(rootBundle, Duration.zero);
  Future<Map<String, dynamic>> read(String name) async =>
      (await loader.load('trip/$name')) as Map<String, dynamic>;
  test('RD-11 đọc đủ ba nhóm và giữ null ở dòng chờ duyệt', () async {
    final raw = await read('trips_user_a');
    final page = TripListEnvelopeDto.fromJson(raw).toDomain();
    expect(page.items, hasLength(3));
    expect(page.counts, (ongoing: 1, upcoming: 1, past: 1));
    expect(page.items.first.nextActivity?.placeName, 'Quán Bà Dưỡng');
    expect(page.items.first.coverImageUrl, isNotNull);
    final pending = TripListEnvelopeDto.fromJson(await read('trips_pending'))
        .toDomain()
        .items
        .single;
    expect(pending.isPending, isTrue);
    expect(pending.phase, isNull);
    expect(pending.title, isNull);
    expect(pending.nextActivity, isNull);
    expect(pending.membership.ownerDisplayName, isNotEmpty);
    final row = raw['data'][0] as Map<String, dynamic>;
    row.addAll({
      'phase': 'archived',
      'scheduleStatus': 'weird',
      'newField': 42,
    });
    final unknown = TripSummaryDto.fromJson(row).toDomain();
    expect(unknown.phase?.name, 'unknown');
    expect(unknown.scheduleStatus?.name, 'unknown');
    final preview = TripDeletionPreviewDto.fromJson(
      (await read('deletion_preview'))['data'],
    ).toDomain();
    expect(preview.otherMemberCount, 2);
    expect(preview.tripId, page.items.first.id);
    final d = preview.willDelete;
    expect(
      [
        d.activityCount,
        d.expenseCount,
        d.memoryCount,
        d.noteCount,
        d.pollCount,
      ],
      [12, 4, 6, 3, 1],
    );
  });
}
