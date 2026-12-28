// TASK-160 · TC-T160-11: nối cờ "đã cho dùng vị trí" với LaunchStore.locationOn hai chiều.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app.dart';
import 'package:travel_connect/app/launch_persistence.dart';
import 'package:travel_connect/app/launch_store.dart';
import 'package:travel_connect/app/location_consent_sync.dart';
import 'package:travel_connect/core/location/location_consent.dart';

import '../support/auth_mocks.dart';
import '../support/profile_scope.dart';

void main() {
  late int saves;
  setUp(() => saves = 0);

  Future<ProviderContainer> pump(WidgetTester tester, LaunchStore store) async {
    await tester.pumpWidget(ProviderScope(
      child: LaunchScope(
        store: store,
        onChanged: () => saves++,
        child: const LocationConsentSync(child: SizedBox.shrink()),
      ),
    ));
    await tester.pump();
    return ProviderScope.containerOf(tester.element(find.byType(LocationConsentSync)), listen: false);
  }

  testWidgets('TC-T160-11 đọc locationOn khi dựng; đổi cờ thì ghi lại và lưu một lần', (tester) async {
    final store = LaunchStore(locationOn: true);
    final container = await pump(tester, store);
    expect(container.read(locationConsentProvider), isTrue);
    expect(saves, 0);

    container.read(locationConsentProvider.notifier).set(false);
    await tester.pump();
    expect(store.locationOn, isFalse);
    expect(saves, 1);
  });

  testWidgets('TC-T160-11 LaunchStore đọc xong sau khi dựng: cờ theo bản mới, không lưu thừa', (tester) async {
    final container = await pump(tester, LaunchStore());
    expect(container.read(locationConsentProvider), isFalse);

    final loaded = LaunchStore(locationOn: true);
    await pump(tester, loaded);
    expect(container.read(locationConsentProvider), isTrue);
    expect(loaded.locationOn, isTrue);
    expect(saves, 0);
  });

  testWidgets('AC-T160-4 app thật: cờ đọc từ bản lưu, đổi cờ thì lưu lại', (tester) async {
    final persistence = await LaunchPersistence.memory();
    await persistence.save(LaunchStore(locationOn: true));
    await tester.pumpWidget(withFakeProfile(TravelConnectApp(authRepository: MockAuthRepository(), persistence: persistence)));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(TravelConnectApp)), listen: false);
    expect(container.read(locationConsentProvider), isTrue);

    container.read(locationConsentProvider.notifier).set(false);
    await tester.pump();
    expect((await persistence.load()).locationOn, isFalse);
  });
}
