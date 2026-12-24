import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/widgets/app_button.dart';

import '../../support/fake_community_navigator.dart';
import 'shared_trip_screen_test.dart' show newRepo, pumpTrip, tapVisible;

/// Ghi lại khoá và dữ liệu gửi đi; [failures] lượt đầu trả lỗi mạng.
class _CopySpy extends MockCommunityRepository {
  _CopySpy({this.failures = 0}) : super(latency: Duration.zero);

  int failures;
  /// Đặt để giữ lượt chép ở trạng thái đang gửi.
  Completer<void>? gate;
  final sent = <({String startDate, int budgetVnd, int? travelerCount, String key})>[];

  @override
  Future<Result<({String tripId, bool isNew})>> copyTrip(
    String sharedTripId, {
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
    required String idempotencyKey,
  }) async {
    sent.add((startDate: startDate, budgetVnd: budgetVnd, travelerCount: travelerCount, key: idempotencyKey));
    await gate?.future;
    if (failures > 0) {
      failures--;
      return const Err(NetworkFailure());
    }
    return super.copyTrip(sharedTripId,
        startDate: startDate, budgetVnd: budgetVnd, travelerCount: travelerCount, idempotencyKey: idempotencyKey);
  }
}

/// Chép được nhưng tải lại chuyến sau đó thì mất mạng.
class _ReloadFailsRepo extends MockCommunityRepository {
  _ReloadFailsRepo() : super(latency: Duration.zero);

  bool _copied = false;

  @override
  Future<Result<({String tripId, bool isNew})>> copyTrip(
    String sharedTripId, {
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
    required String idempotencyKey,
  }) {
    _copied = true;
    return super.copyTrip(sharedTripId,
        startDate: startDate, budgetVnd: budgetVnd, travelerCount: travelerCount, idempotencyKey: idempotencyKey);
  }

  @override
  Future<Result<SharedTripDetail>> fetchSharedTrip(String sharedTripId) async =>
      _copied ? const Err(OfflineFailure()) : await super.fetchSharedTrip(sharedTripId);
}

final _submit = find.widgetWithText(AppButton, 'Chép lịch này');
final _budget = find.byKey(const Key('sharedTripBudgetField'));
final _date = find.byKey(const Key('sharedTripDateField'));

/// Nút mờ khi thiếu ô nhưng vẫn bấm được (MASTER §5).
bool _dimmed(WidgetTester tester) {
  final button = tester.widget<AppButton>(_submit);
  expect(button.onPressed, isNotNull);
  return button.dimmed;
}

/// Câu [text] có nằm trong vùng tự đọc của trình đọc màn hình không.
bool _isLive(WidgetTester tester, String text) => find
    .ancestor(of: find.text(text), matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.liveRegion == true))
    .evaluate()
    .isNotEmpty;

Future<void> _openCopyForm(WidgetTester tester) async {
  await tapVisible(tester, find.text('Dùng lịch này'));
  await tester.tap(find.text('Chép nguyên lịch'));
  await tester.pumpAndSettle();
}

void main() {
  late FakeCommunityNavigator navigator;
  setUp(() => navigator = FakeCommunityNavigator());

  testWidgets('chép xong mà tải lại lỗi thì vẫn mở được chuyến đã chép, không hỏi chép lại', (tester) async {
    await pumpTrip(tester, _ReloadFailsRepo(), navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.pump();
    await tapVisible(tester, _submit);

    await tapVisible(tester, find.text('Dùng lịch này'));
    expect(find.text('Chép nguyên lịch'), findsNothing);
    await tester.tap(find.text('Mở chuyến đã chép'));
    await tester.pumpAndSettle();
    expect(navigator.calls, ['my-trip:copy-t1']);
  });

  testWidgets('tấm Dùng lịch này có hai lựa chọn kèm tên chuyến', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1');

    await tapVisible(tester, find.text('Dùng lịch này'));

    expect(find.text('Chép nguyên lịch'), findsOneWidget);
    expect(find.text('Thành chuyến của bạn, sửa thoải mái'), findsOneWidget);
    expect(find.text('Nhờ AI chỉnh'), findsOneWidget);
    expect(find.text('Theo số ngày, số người và ngân sách'), findsOneWidget);
    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Đà Nẵng, Hội An')), findsOneWidget);
  });

  testWidgets('TC-T093-4 / AC-T093-2: chép xong báo đúng câu, mở lại tấm thì mở chuyến đã chép', (tester) async {
    final repo = _CopySpy();
    await pumpTrip(tester, repo, navigator, 't1');
    await _openCopyForm(tester);

    // Ngày gốc chưa qua thì điền sẵn; còn thiếu ngân sách.
    expect(find.text('09/12/2026'), findsOneWidget);
    expect(_dimmed(tester), isTrue);
    await tester.enterText(_budget, '3000000');
    await tester.pump();
    expect(find.text('3.000.000'), findsOneWidget);
    await tapVisible(tester, _submit);

    expect(find.text('Đã chép vào Chuyến đi của tôi'), findsOneWidget);
    expect(repo.sent.single.startDate, '2026-12-09');
    expect(repo.sent.single.budgetVnd, 3000000);
    expect(repo.sent.single.travelerCount, isNull);
    expect(find.text('4 lượt dùng\n189 lượt xem'), findsOneWidget);

    await tapVisible(tester, find.text('Dùng lịch này'));
    expect(find.text('Chép nguyên lịch'), findsNothing);
    expect(find.text('Bạn đã chép lịch này'), findsOneWidget);
    await tester.tap(find.text('Mở chuyến đã chép'));
    await tester.pumpAndSettle();
    expect(navigator.calls, ['my-trip:copy-t1']);
  });

  testWidgets('AC-T093-3: ngày gốc đã qua thì để trống, thiếu ngày hoặc ngân sách thì nút mờ', (tester) async {
    final repo = _CopySpy();
    await pumpTrip(tester, repo, navigator, 't1', today: DateTime(2026, 12, 24));
    await _openCopyForm(tester);

    expect(find.text('Chọn ngày'), findsOneWidget);
    await tester.enterText(_budget, '2000000');
    await tester.pump();
    expect(_dimmed(tester), isTrue);

    await tester.tap(_date);
    await tester.pumpAndSettle();
    // Ngày trước hôm nay không chọn được.
    await tester.tap(find.text('23'));
    await tester.tap(find.text('28'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('28/12/2026'), findsOneWidget);
    expect(_dimmed(tester), isFalse);

    await tester.enterText(_budget, '');
    await tester.pump();
    expect(_dimmed(tester), isTrue);
    expect(repo.sent, isEmpty);
  });

  testWidgets('AC-T093-3, TC-T093-10: bấm khi thiếu ô thì cuộn tới ô đầu, báo dưới từng ô, không gửi', (tester) async {
    final repo = _CopySpy();
    await pumpTrip(tester, repo, navigator, 't1',
        today: DateTime(2026, 12, 24), size: const Size(360, 380), textScale: 1.3);
    await _openCopyForm(tester);
    await tapVisible(tester, _submit);

    expect(find.text('Chọn ngày đi.'), findsOneWidget);
    expect(find.text('Nhập ngân sách cả chuyến.'), findsOneWidget);
    expect(repo.sent, isEmpty);
    expect(_date.hitTestable(), findsOneWidget);
    // Trình đọc màn hình đọc lỗi của ô thiếu đầu tiên.
    expect(_isLive(tester, 'Chọn ngày đi.'), isTrue);
    expect(_isLive(tester, 'Nhập ngân sách cả chuyến.'), isFalse);

    await tester.enterText(_budget, '2000000');
    await tester.pumpAndSettle();
    expect(find.text('Nhập ngân sách cả chuyến.'), findsNothing);
    expect(find.text('Chọn ngày đi.'), findsOneWidget);
  });

  testWidgets('AC-T093-3: chỉ thiếu ngân sách thì cuộn tới ô ngân sách, bỏ lỗi máy chủ cũ', (tester) async {
    final repo = _CopySpy(failures: 1);
    await pumpTrip(tester, repo, navigator, 't1', size: const Size(360, 380), textScale: 1.3);
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.pump();
    await tapVisible(tester, _submit);
    expect(find.text('Chưa làm được. Bạn thử lại nhé.'), findsOneWidget);

    await tester.enterText(_budget, '');
    await tester.pump();
    await tapVisible(tester, _submit);
    expect(find.text('Chưa làm được. Bạn thử lại nhé.'), findsNothing);
    expect(find.text('Chọn ngày đi.'), findsNothing);
    expect(_budget.hitTestable(), findsOneWidget);
    expect(_isLive(tester, 'Nhập ngân sách cả chuyến.'), isTrue);
    expect(repo.sent, hasLength(1));
  });

  testWidgets('chép lỗi thì giữ lựa chọn, thử lại giữ nguyên Idempotency-Key', (tester) async {
    final repo = _CopySpy(failures: 1);
    await pumpTrip(tester, repo, navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.enterText(find.byKey(const Key('sharedTripTravelersField')), '3');
    await tester.pump();

    await tapVisible(tester, _submit);
    expect(find.text('Chưa làm được. Bạn thử lại nhé.'), findsOneWidget);
    expect(find.text('3.000.000'), findsOneWidget);

    await tapVisible(tester, _submit);

    expect(repo.sent.map((s) => s.travelerCount), [3, 3]);
    expect(repo.sent[1].key, repo.sent[0].key);
    expect(find.text('Đã chép vào Chuyến đi của tôi'), findsOneWidget);
  });

  testWidgets('đổi nội dung sau khi lỗi thì dùng khoá mới', (tester) async {
    final repo = _CopySpy(failures: 1);
    await pumpTrip(tester, repo, navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.pump();
    await tapVisible(tester, _submit);

    await tester.enterText(_budget, '4000000');
    await tester.pump();
    await tapVisible(tester, _submit);

    expect(repo.sent[1].key, isNot(repo.sent[0].key));
  });

  testWidgets('đang chép thì nút bận, không gửi hai lần, không đóng được tấm', (tester) async {
    final repo = _CopySpy()..gate = Completer<void>();
    await pumpTrip(tester, repo, navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.pump();
    await tester.ensureVisible(_submit);
    await tester.pumpAndSettle();

    await tester.tap(_submit);
    await tester.pump();
    expect(tester.widget<AppButton>(_submit).busy, isTrue);
    await tester.tap(_submit);
    // Chạm ra ngoài tấm.
    await tester.tapAt(const Offset(10, 10));
    await tester.pump(const Duration(seconds: 1));
    expect(_submit, findsOneWidget);
    expect(repo.sent, hasLength(1));

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(_submit, findsNothing);
    expect(find.text('Đã chép vào Chuyến đi của tôi'), findsOneWidget);
  });

  testWidgets('TC-T093-8: rộng 360, chữ 130% hai tấm không tràn', (tester) async {
    await pumpTrip(tester, newRepo(), navigator, 't1', size: const Size(360, 640), textScale: 1.3);

    await tapVisible(tester, find.text('Dùng lịch này'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Chép nguyên lịch'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
