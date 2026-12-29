import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/data/mock_community_repository.dart';
import 'package:travel_connect/core/shared/community/domain/community_models.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart' show AppField;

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

/// TASK-113: chép trả lỗi do máy chủ kiểm ô, [failure] cố định.
class _CopyFailsRepo extends MockCommunityRepository {
  _CopyFailsRepo(this.failure) : super(latency: Duration.zero);

  final Failure failure;

  @override
  Future<Result<({String tripId, bool isNew})>> copyTrip(
    String sharedTripId, {
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
    required String idempotencyKey,
  }) async =>
      Err(failure);
}

/// TASK-113: đã chép từ trước nên máy chủ trả chuyến cũ, `isNew = false` (R-08.5).
class _AlreadyCopiedRepo extends MockCommunityRepository {
  _AlreadyCopiedRepo() : super(latency: Duration.zero);

  @override
  Future<Result<({String tripId, bool isNew})>> copyTrip(
    String sharedTripId, {
    required String startDate,
    required int budgetVnd,
    int? travelerCount,
    required String idempotencyKey,
  }) async =>
      const Ok((tripId: 'copy-t1', isNew: false));
}

/// Như app thật: `openMyTrip` chỉ xong khi người dùng đóng màn lịch, tức là không bao giờ trong test.
class _HangingNavigator extends FakeCommunityNavigator {
  @override
  Future<void> openMyTrip(BuildContext context, String tripId) {
    calls.add('my-trip:$tripId');
    return Completer<void>().future;
  }
}

/// Câu lỗi [text] nằm trong ô chứa [field] (ô là một `AppField`).
Finder _inField(Finder field, String text) =>
    find.descendant(of: find.ancestor(of: field, matching: find.byType(AppField)).first, matching: find.text(text));

final _submit = find.widgetWithText(AppButton, 'Chép lịch này');
final _budget = find.byKey(const Key('sharedTripBudgetField'));
final _date = find.byKey(const Key('sharedTripDateField'));
final _travelers = find.byKey(const Key('sharedTripTravelersField'));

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
    expect(navigator.calls, ['my-trip:copy-t1']);

    await tapVisible(tester, find.text('Dùng lịch này'));
    expect(find.text('Chép nguyên lịch'), findsNothing);
    await tester.tap(find.text('Mở chuyến đã chép'));
    await tester.pumpAndSettle();
    expect(navigator.calls, ['my-trip:copy-t1', 'my-trip:copy-t1']);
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
    expect(navigator.calls, ['my-trip:copy-t1']);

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
    expect(navigator.calls, ['my-trip:copy-t1', 'my-trip:copy-t1']);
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

  testWidgets('TC-T113-8 / AC-T113-4: 422 có fieldErrors ở budgetVnd thì câu hiện dưới ô ngân sách, không ở câu chung',
      (tester) async {
    final repo = _CopyFailsRepo(const ApiFailure(
      code: 'TRIP_VALIDATION_FAILED',
      messageVi: 'Dữ liệu chưa hợp lệ.',
      fieldErrors: [
        FieldError(field: 'budgetVnd', code: 'TRIP_BUDGET_TOO_LOW', messageVi: 'Ngân sách tối thiểu 100.000 đ'),
      ],
    ));
    await pumpTrip(tester, repo, navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '5000');
    await tester.pump();
    await tapVisible(tester, _submit);

    expect(_inField(_budget, 'Ngân sách tối thiểu 100.000 đ'), findsOneWidget);
    expect(find.text('Ngân sách tối thiểu 100.000 đ'), findsOneWidget);
    expect(find.text('Dữ liệu chưa hợp lệ.'), findsNothing);
    expect(navigator.calls, isEmpty);
  });

  testWidgets('FR-T113-5: ngày đã qua và số người về đúng ô; fieldError lạ thì câu chung hiện', (tester) async {
    final repo = _CopyFailsRepo(const ApiFailure(
      code: 'TRIP_VALIDATION_FAILED',
      messageVi: 'Dữ liệu chưa hợp lệ.',
      fieldErrors: [
        FieldError(field: 'startDate', code: 'TRIP_START_DATE_IN_PAST', messageVi: 'Ngày đi đã qua.'),
        FieldError(field: 'travelerCount', code: 'TRIP_TRAVELER_COUNT_INVALID', messageVi: 'Số người từ 1 đến 20.'),
        FieldError(field: 'noiKhac', code: 'X', messageVi: 'Ô không có trong biểu mẫu.'),
      ],
    ));
    await pumpTrip(tester, repo, navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.enterText(find.byKey(const Key('sharedTripTravelersField')), '99');
    await tester.pump();
    await tapVisible(tester, _submit);

    expect(_inField(_date, 'Ngày đi đã qua.'), findsOneWidget);
    expect(_inField(find.byKey(const Key('sharedTripTravelersField')), 'Số người từ 1 đến 20.'), findsOneWidget);
    // Còn một fieldError không khớp ô nào nên câu chung vẫn hiện.
    expect(find.text('Dữ liệu chưa hợp lệ.'), findsOneWidget);
  });

  testWidgets('FR-T113-5: máy chủ báo lỗi ô thì cuộn tới ô lỗi đầu tiên, trình đọc màn hình đọc câu đó', (tester) async {
    final repo = _CopyFailsRepo(const ApiFailure(
      code: 'TRIP_VALIDATION_FAILED',
      messageVi: 'Dữ liệu chưa hợp lệ.',
      fieldErrors: [
        FieldError(field: 'travelerCount', code: 'TRIP_TRAVELER_COUNT_INVALID', messageVi: 'Số người từ 1 đến 20.'),
        FieldError(field: 'startDate', code: 'TRIP_START_DATE_IN_PAST', messageVi: 'Ngày đi đã qua.'),
      ],
    ));
    await pumpTrip(tester, repo, navigator, 't1', size: const Size(360, 300), textScale: 1.3);
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.enterText(_travelers, '99');
    await tester.pump();
    await tester.ensureVisible(_submit);
    await tester.pumpAndSettle();
    // Đang ở cuối biểu mẫu, ô ngày bị cuộn khuất.
    expect(_date.hitTestable(), findsNothing);
    await tester.tap(_submit);
    await tester.pumpAndSettle();

    expect(_date.hitTestable(), findsOneWidget);
    expect(_isLive(tester, 'Ngày đi đã qua.'), isTrue);
    expect(_isLive(tester, 'Số người từ 1 đến 20.'), isFalse);
  });

  testWidgets('FR-T113-5: sửa ô nào thì bỏ câu lỗi máy chủ của ô đó, ô khác giữ nguyên', (tester) async {
    final repo = _CopyFailsRepo(const ApiFailure(
      code: 'TRIP_VALIDATION_FAILED',
      messageVi: 'Dữ liệu chưa hợp lệ.',
      fieldErrors: [
        FieldError(field: 'budgetVnd', code: 'TRIP_BUDGET_TOO_LOW', messageVi: 'Ngân sách tối thiểu 100.000 đ'),
        FieldError(field: 'travelerCount', code: 'TRIP_TRAVELER_COUNT_INVALID', messageVi: 'Số người từ 1 đến 20.'),
      ],
    ));
    await pumpTrip(tester, repo, navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '5000');
    await tester.enterText(_travelers, '99');
    await tester.pump();
    await tapVisible(tester, _submit);

    await tester.enterText(_budget, '3000000');
    await tester.pumpAndSettle();
    expect(find.text('Ngân sách tối thiểu 100.000 đ'), findsNothing);
    expect(find.text('Số người từ 1 đến 20.'), findsOneWidget);

    await tester.enterText(_travelers, '2');
    await tester.pumpAndSettle();
    expect(find.text('Số người từ 1 đến 20.'), findsNothing);
  });

  testWidgets('lỗi không có fieldErrors (vd chép chuyến của mình) thì câu messageVi hiện ở câu chung', (tester) async {
    final repo = _CopyFailsRepo(const ApiFailure(code: 'COMMUNITY_COPY_OWN_TRIP', messageVi: 'Đây là chuyến của bạn.'));
    await pumpTrip(tester, repo, navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.pump();
    await tapVisible(tester, _submit);

    expect(find.text('Đây là chuyến của bạn.'), findsOneWidget);
    expect(navigator.calls, isEmpty);
  });

  testWidgets('TC-T113-14 / AC-T113-3: chép trả isNew=false thì mở chuyến cũ, không báo "Đã chép vào Chuyến đi của tôi"',
      (tester) async {
    await pumpTrip(tester, _AlreadyCopiedRepo(), navigator, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.pump();
    await tapVisible(tester, _submit);

    expect(navigator.calls, ['my-trip:copy-t1']);
    expect(find.text('Đã chép vào Chuyến đi của tôi'), findsNothing);
  });

  testWidgets('FR-T113-5: báo "Đã chép" trước khi mở chuyến, không đợi người dùng đóng màn lịch', (tester) async {
    final hanging = _HangingNavigator();
    await pumpTrip(tester, _CopySpy(), hanging, 't1');
    await _openCopyForm(tester);
    await tester.enterText(_budget, '3000000');
    await tester.pump();
    await tapVisible(tester, _submit);

    expect(hanging.calls, ['my-trip:copy-t1']);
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
