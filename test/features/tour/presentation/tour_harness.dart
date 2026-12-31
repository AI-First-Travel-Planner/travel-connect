import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/l10n/gen/app_localizations.dart';
import 'package:travel_connect/core/links/external_link_opener.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/features/tour/state/tour_controllers.dart';

import '../../../support/fake_place_repository.dart' show FakeLinkOpener;
import '../../../support/fake_tour_repository.dart';

/// Nút quay lại ở đầu màn: `AppIconButton` có nhãn đọc, không có tooltip.
final backButton = find.byWidgetPredicate((w) => w is AppIconButton && w.label == 'Quay lại');

class FakeTourCatalog implements DestinationCatalogRepository {
  var calls = 0;

  @override
  Future<Result<List<Destination>>> fetchAll() async {
    calls++;
    return const Ok([
      Destination(id: 'dn', name: 'Đà Nẵng', province: ''),
      Destination(id: 'ha', name: 'Hội An', province: ''),
    ]);
  }
}

/// Dựng [home] trên một màn trước đó, để nút quay lại có chỗ về.
Future<void> pumpTour(
  WidgetTester tester,
  Widget home, {
  required FakeTourRepository repo,
  ExternalLinkOpener? links,
  FakeTourCatalog? catalog,
  Size size = const Size(400, 2400),
  double scale = 1,
  bool settle = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  // Một ca có thể dựng nhiều lần: bỏ cây cũ để không giữ màn và provider của lần trước.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tourRepositoryProvider.overrideWithValue(repo),
        externalLinkOpenerProvider.overrideWithValue(links ?? FakeLinkOpener()),
        destinationCatalogRepositoryProvider.overrideWithValue(catalog ?? FakeTourCatalog()),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => home)),
              child: const Text('mở'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
}
