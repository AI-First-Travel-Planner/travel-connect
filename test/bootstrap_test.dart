import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/bootstrap.dart';
import 'package:travel_connect/core/result/failure.dart';

void main() {
  group('bootstrap: tắt tự thử lại của Riverpod 3 (rule 04, quyết định 20/12)', () {
    testWidgets('gốc app là ProviderScope có retry trả null cho mọi lỗi', (tester) async {
      final root = appRoot(const [], child: const SizedBox.shrink());
      expect(root, isA<ProviderScope>());
      final retry = (root as ProviderScope).retry;
      expect(retry, isNotNull);
      expect(retry!(0, const OfflineFailure()), isNull);
      expect(retry(3, Exception('x')), isNull);
    });

    testWidgets('provider lỗi chỉ chạy một lần, đứng yên ở AsyncError, không retrying', (tester) async {
      var calls = 0;
      final provider = FutureProvider<int>((ref) async {
        calls++;
        throw const OfflineFailure();
      });
      AsyncValue<int>? seen;
      await tester.pumpWidget(appRoot(
        const [],
        child: Consumer(
          builder: (context, ref, _) {
            seen = ref.watch(provider);
            return const SizedBox.shrink();
          },
        ),
      ));
      await tester.pump(const Duration(seconds: 60));
      expect(calls, 1);
      expect(seen!.hasError, isTrue);
      expect(seen!.isLoading, isFalse);
      expect(seen!.retrying, isFalse);
    });
  });
}
