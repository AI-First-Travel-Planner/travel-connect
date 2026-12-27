// TASK-125 · Dữ liệu mẫu chỉ có ở dev và staging; bản prod mở màn chờ RD-04 (AC-T125-7).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/community_navigator.dart';
import 'package:travel_connect/app/shell/placeholder_screen.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/di/data_overrides.dart';
import 'package:travel_connect/core/di/sample_overrides.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/community/state/community_interactions.dart';
import 'package:travel_connect/core/shared/community/state/community_providers.dart';
import 'package:travel_connect/features/search/domain/search_models.dart';
import 'package:travel_connect/features/search/presentation/search_screen.dart';
import 'package:travel_connect/features/search/state/search_controller.dart';

Future<void> _open(
  WidgetTester tester,
  List<Override> overrides,
  Future<void> Function(BuildContext context) go,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(builder: (context) => TextButton(onPressed: () => go(context), child: const Text('mở'))),
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
}

String? _placeholder(WidgetTester tester) =>
    tester.widgetList<PlaceholderScreen>(find.byType(PlaceholderScreen)).firstOrNull?.code;

void main() {
  const navigator = AppCommunityNavigator();

  testWidgets('TC-T125-16: chưa gắn dữ liệu mẫu thì mở màn chờ RD-04', (tester) async {
    await _open(tester, remoteOverrides, navigator.openSearch);
    expect(_placeholder(tester), 'RD-04');
    expect(find.byType(SearchScreen), findsNothing);
  });

  testWidgets('TC-T125-16: gắn dữ liệu mẫu thì mở màn Tìm', (tester) async {
    await _open(tester, [...remoteOverrides, ...sampleOverrides], navigator.openSearch);
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(_placeholder(tester), isNull);
  });

  testWidgets('Tour, sự kiện, đóng góp địa điểm mở màn chờ của mình', (tester) async {
    for (final (go, code) in <(Future<void> Function(BuildContext), String)>[
      ((c) => navigator.openTour(c, 'tour-1'), 'RD-19'),
      ((c) => navigator.openEvent(c, 'event-1'), 'RD-25'),
      (navigator.openContribution, 'RD-42'),
    ]) {
      await _open(tester, remoteOverrides, go);
      expect(_placeholder(tester), code);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Bản mẫu đọc người đang bị chặn lúc gọi, và bỏ lời tìm khi hết phiên', (tester) async {
    final container = ProviderContainer(overrides: [...remoteOverrides, ...sampleOverrides], retry: (_, _) => null);
    addTearDown(container.dispose);
    Future<List<SearchGroup>> find() async {
      final reply = container.read(searchRepositoryProvider)!.searchAll('minh anh');
      await tester.pump(const Duration(seconds: 1));
      return (await reply as Ok<List<SearchGroup>>).value;
    }

    expect(await find(), isNotEmpty);
    final blocking = container.read(communityInteractionsProvider.notifier).setBlocked('u-minh-anh', true);
    await tester.pump(const Duration(seconds: 1));
    await blocking;
    expect(await find(), isEmpty);

    final before = container.read(searchRepositoryProvider);
    container.invalidate(communitySessionProvider);
    expect(container.read(searchRepositoryProvider), isNot(same(before)));
  });

  test('TC-T125-17: chỉ bản dev, staging import dữ liệu mẫu', () {
    List<String> importers(String file) => [
          for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
            if (f.path.endsWith('.dart') && RegExp("import '[^']*$file'").hasMatch(f.readAsStringSync()))
              f.path.replaceAll(r'\', '/'),
        ]..sort();
    expect(importers('sample_overrides.dart'), ['lib/main_dev.dart', 'lib/main_staging.dart']);
    expect(importers('sample_search_repository.dart'), ['lib/core/di/sample_overrides.dart']);
  });
}
