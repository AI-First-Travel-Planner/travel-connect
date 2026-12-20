import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/widgets/app_button.dart';
import 'package:travel_connect/core/widgets/async_state_view.dart';
import 'package:travel_connect/core/widgets/skeleton.dart';

Widget _host(AsyncValue<List<int>> value, {VoidCallback? onRetry}) {
  return MaterialApp(
    locale: const Locale('vi'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: AsyncStateView<List<int>>(
        value: value,
        isEmpty: (l) => l.isEmpty,
        onRetry: onRetry ?? () {},
        data: (l) => Text('${l.length} mục'),
      ),
    ),
  );
}

void main() {
  group('TC-05 AsyncStateView', () {
    testWidgets('AsyncLoading chưa có dữ liệu: sau 300 ms thấy khung xương', (tester) async {
      await tester.pumpWidget(_host(const AsyncLoading<List<int>>()));
      expect(find.byType(Skeleton), findsNothing);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Skeleton), findsWidgets);
    });

    testWidgets('AsyncError(OfflineFailure): thấy MSG-NET', (tester) async {
      await tester.pumpWidget(_host(AsyncError<List<int>>(const OfflineFailure(), StackTrace.empty)));
      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsOneWidget);
    });

    testWidgets('AsyncError(ServerFailure): thấy MSG-ERR, Thử lại gọi onRetry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(_host(
        AsyncError<List<int>>(const ServerFailure(correlationId: 'abc'), StackTrace.empty),
        onRetry: () => retries++,
      ));
      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
      expect(find.text('Mã tham chiếu: abc'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Thử lại'));
      expect(retries, 1);
    });

    testWidgets('AsyncData rỗng: thấy câu mặc định', (tester) async {
      await tester.pumpWidget(_host(const AsyncData<List<int>>([])));
      expect(find.text('Chưa có gì ở đây'), findsOneWidget);
    });

    testWidgets('AsyncData có phần tử: dựng data', (tester) async {
      await tester.pumpWidget(_host(const AsyncData<List<int>>([1, 2])));
      expect(find.text('2 mục'), findsOneWidget);
      expect(find.byType(Skeleton), findsNothing);
    });

    testWidgets('đang tải lại mà có dữ liệu cũ: giữ nội dung cũ, không khung xương', (tester) async {
      // copyWithPrevious chỉ dùng được trong gói Riverpod; trạng thái tải lại thật lấy từ provider bị invalidate.
      final reload = _Reload();
      await tester.pumpWidget(reload.host());
      reload.pending.removeAt(0).complete([1]);
      await tester.pump();
      expect(find.text('1 mục'), findsOneWidget);

      reload.container.invalidate(reload.provider);
      await tester.pump();
      final state = reload.container.read(reload.provider);
      expect(state.isLoading && state.hasValue, isTrue);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('1 mục'), findsOneWidget);
      expect(find.byType(Skeleton), findsNothing);
    });

    testWidgets('tham số rỗng được truyền xuống StateView', (tester) async {
      var taps = 0;
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AsyncStateView<List<int>>(
            value: const AsyncData<List<int>>([]),
            isEmpty: (l) => l.isEmpty,
            onRetry: () {},
            data: (l) => Text('${l.length} mục'),
            emptyMessage: 'Bạn chưa có chuyến đi nào',
            emptyActionLabel: 'Lên lịch với AI',
            onEmptyAction: () => taps++,
          ),
        ),
      ));
      expect(find.text('Bạn chưa có chuyến đi nào'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Lên lịch với AI'));
      expect(taps, 1);
    });

    testWidgets('khung xương do màn truyền được dùng khi tải', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AsyncStateView<List<int>>(
            value: const AsyncLoading<List<int>>(),
            isEmpty: (l) => l.isEmpty,
            onRetry: () {},
            data: (l) => Text('${l.length} mục'),
            skeleton: const SizedBox(key: Key('mine'), height: 10),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('mine')), findsOneWidget);
    });

    testWidgets('thử lại sau lỗi (đang tải, chưa có dữ liệu) hiện khung xương', (tester) async {
      final reload = _Reload();
      await tester.pumpWidget(reload.host());
      reload.pending.removeAt(0).completeError(const ServerFailure());
      await tester.pump();
      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);

      reload.container.invalidate(reload.provider);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Skeleton), findsWidgets);
      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsNothing);
    });

    testWidgets('AsyncError còn dữ liệu cũ (không đang tải): hiện lỗi, không giữ nội dung cũ', (tester) async {
      final reload = _Reload();
      await tester.pumpWidget(reload.host());
      reload.pending.removeAt(0).complete([1]);
      await tester.pump();
      expect(find.text('1 mục'), findsOneWidget);

      reload.container.invalidate(reload.provider);
      await tester.pump();
      reload.pending.removeAt(0).completeError(const ServerFailure(correlationId: 'k7'));
      await tester.pump();
      await tester.pump();
      final state = reload.container.read(reload.provider);
      expect(state.hasValue && state.hasError && !state.isLoading, isTrue);
      expect(find.text('Đã có lỗi xảy ra. Vui lòng thử lại.'), findsOneWidget);
      expect(find.text('Mã tham chiếu: k7'), findsOneWidget);
      expect(find.text('1 mục'), findsNothing);
    });

    testWidgets('đang thử lại mà còn dữ liệu cũ (loading + hasValue + retrying): giữ nội dung cũ', (tester) async {
      final reload = _Reload(autoRetry: true);
      await tester.pumpWidget(reload.host());
      reload.pending.removeAt(0).complete([1]);
      await tester.pump();

      reload.container.invalidate(reload.provider);
      await tester.pump();
      reload.pending.removeAt(0).completeError(const OfflineFailure());
      await tester.pump();
      expect(reload.container.read(reload.provider).retrying, isTrue);

      await tester.pump(const Duration(milliseconds: 250));
      final state = reload.container.read(reload.provider);
      expect(state.isLoading && state.hasValue && state.retrying, isTrue);
      expect(find.text('1 mục'), findsOneWidget);
      expect(find.byType(Skeleton), findsNothing);
      expect(find.text('Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      reload.container.dispose();
    });
  });

  group('retry mặc định của Riverpod 3 (quyết định 20/12)', () {
    testWidgets('mất mạng, không tắt retry: hiện MSG-NET, không hiện khung xương lúc đang thử lại', (tester) async {
      const msgNet = 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
      var calls = 0;
      final provider = FutureProvider<List<int>>((ref) async {
        calls++;
        await Future<void>.delayed(const Duration(seconds: 1));
        throw const OfflineFailure();
      });
      await tester.pumpWidget(ProviderScope(
        child: Consumer(builder: (context, ref, _) => _host(ref.watch(provider))),
      ));

      // Lần gọi đầu chưa có lỗi nào: khung xương là đúng. Qua 1 giây lỗi mất mạng hiện ra.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      await tester.pump();
      expect(find.text(msgNet), findsOneWidget);

      // Từ đây Riverpod thử lại (0,2 s, rồi mỗi lượt chờ 1 giây): không lúc nào được quay về khung xương.
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(Skeleton), findsNothing, reason: 'sau ${(i + 1) * 100} ms thử lại');
        expect(find.text(msgNet), findsOneWidget, reason: 'sau ${(i + 1) * 100} ms thử lại');
      }
      expect(calls, greaterThan(1), reason: 'phải có thử lại thật thì ca này mới có ý nghĩa');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    });
  });
}

/// Provider giả chờ ta hoàn tất từng lần gọi, để dựng đúng trạng thái "đang tải lại".
class _Reload {
  _Reload({this.autoRetry = false});

  final bool autoRetry;
  final pending = <Completer<List<int>>>[];
  late final provider = FutureProvider<List<int>>((ref) {
    final completer = Completer<List<int>>();
    pending.add(completer);
    return completer.future;
  });
  // Riverpod 3 tự thử lại provider lỗi; mặc định tắt để ca lỗi đứng yên ở AsyncError.
  // `autoRetry` giữ retry mặc định của Riverpod cho ca kiểm trạng thái `retrying`.
  late final container = ProviderContainer(retry: autoRetry ? null : (_, _) => null);

  Widget host() => UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => _host(ref.watch(provider)),
        ),
      );
}
