// TASK-002 · TC-06: bộ đọc fixture có độ trễ giả và công tắc kịch bản.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/mock/fixture_loader.dart';
import 'package:travel_connect/core/mock/mock_scenario.dart';
import 'package:travel_connect/core/result/failure.dart';

/// Bộ asset trong bộ nhớ để test độ trễ mà không chạm đĩa dưới đồng hồ giả.
class _MemoryBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = Uint8List.fromList(utf8.encode('{"error":{"code":"ACCOUNT_PROFILE_INVALID"}}'));
    return ByteData.sublistView(bytes);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FixtureLoader', () {
    test('đọc assets/fixtures/common/error_profile_invalid.json và giải mã JSON', () async {
      final json = await FixtureLoader(rootBundle, Duration.zero).load('common/error_profile_invalid') as Map<String, dynamic>;

      expect((json['error'] as Map<String, dynamic>)['code'], 'ACCOUNT_PROFILE_INVALID');
    });

    testWidgets('chưa xong trước độ trễ cấu hình, xong sau đúng độ trễ đó', (tester) async {
      final loader = FixtureLoader(_MemoryBundle(), const Duration(milliseconds: 400));
      Object? result;
      var done = false;
      loader.load('common/x').then((v) {
        result = v;
        done = true;
      });

      await tester.pump(const Duration(milliseconds: 399));
      expect(done, isFalse);

      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(done, isTrue);
      expect(((result! as Map<String, dynamic>)['error'] as Map<String, dynamic>)['code'], 'ACCOUNT_PROFILE_INVALID');
    });

    test('đường dẫn không có thì ném lỗi đọc asset, không đổi thành Failure', () async {
      await expectLater(
        FixtureLoader(rootBundle, Duration.zero).load('common/khong_co'),
        throwsA(anything),
      );
    });
  });

  group('scenarioFailure', () {
    test('normal và empty không có lỗi (empty để repository tự trả rỗng)', () {
      expect(scenarioFailure(MockScenario.normal), isNull);
      expect(scenarioFailure(MockScenario.empty), isNull);
    });

    test('error là server COMMON_INTERNAL_ERROR', () {
      final failure = scenarioFailure(MockScenario.error) as ServerFailure;
      expect(failure.code, 'COMMON_INTERNAL_ERROR');
      expect(failure.messageVi, 'Có lỗi xảy ra, vui lòng thử lại.');
    });

    test('offline là offline', () {
      expect(scenarioFailure(MockScenario.offline), isA<OfflineFailure>());
    });

    test('quotaExceeded là api PLANNER_QUOTA_EXCEEDED với cả hai câu', () {
      final failure = scenarioFailure(MockScenario.quotaExceeded) as ApiFailure;
      expect(failure.code, 'PLANNER_QUOTA_EXCEEDED');
      expect(failure.messageVi, 'Hết lượt lên lịch hôm nay.');
      expect(failure.messageEn, 'You have used all planning requests for today.');
    });
  });

  group('mockScenarioProvider', () {
    test('mặc định normal, đổi được lúc chạy', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(mockScenarioProvider), MockScenario.normal);

      container.read(mockScenarioProvider.notifier).select(MockScenario.offline);

      expect(container.read(mockScenarioProvider), MockScenario.offline);
    });
  });
}
