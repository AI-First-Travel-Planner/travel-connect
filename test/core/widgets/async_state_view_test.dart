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
  });
}

/// Provider giả chờ ta hoàn tất từng lần gọi, để dựng đúng trạng thái "đang tải lại".
class _Reload {
  final pending = <Completer<List<int>>>[];
  late final provider = FutureProvider<List<int>>((ref) {
    final completer = Completer<List<int>>();
    pending.add(completer);
    return completer.future;
  });
  // Riverpod 3 tự thử lại provider lỗi; tắt đi để ca lỗi đứng yên ở AsyncError.
  late final container = ProviderContainer(retry: (_, _) => null);

  Widget host() => UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => _host(ref.watch(provider)),
        ),
      );
}
