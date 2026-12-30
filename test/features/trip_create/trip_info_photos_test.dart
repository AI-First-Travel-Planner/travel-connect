// TASK-180 · TC-T180-5b, 9, 12 → 15: ảnh điểm đến từ máy chủ ở RD-31, Chọn điểm đến, Thứ tự điểm đến.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/app/app_state.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/l10n/strings.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/result/failure.dart';
import 'package:travel_connect/core/result/result.dart';
import 'package:travel_connect/core/shared/destinations/domain/destination_catalog_repository.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_catalog_provider.dart';
import 'package:travel_connect/core/shared/destinations/state/destination_photos_provider.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';
import 'package:travel_connect/core/widgets/place_image.dart';
import 'package:travel_connect/features/trip_create/presentation/trip_info_screen.dart';
import 'package:travel_connect/features/trip_create/state/destination_order_controller.dart';

import '../../core/shared/destinations/destination_photo_loader_test.dart'
    show destinationPhoto, setImageStatus, settleImages, testWithPhotos;
import '../../support/fake_destination_order_repository.dart';

Destination _place(String id, String name, {String? author, bool photos = true}) => Destination(
  id: id,
  name: name,
  province: '',
  photos: photos ? [destinationPhoto(author ?? 'Tác giả $id')] : const [],
  coverPhoto: photos ? destinationPhoto(author ?? 'Tác giả $id', width: 320, height: 320) : null,
);

final _daNang = _place('dn', 'Đà Nẵng');
final _hoiAn = _place('ha', 'Hội An');
final _hue = _place('hue', 'Huế');
final _all = [_daNang, _hoiAn, _hue];

class _Photos implements DestinationCatalogRepository {
  _Photos(this.handler);
  FutureOr<Result<List<Destination>>> Function() handler;
  int calls = 0;

  @override
  Future<Result<List<Destination>>> fetchAll() async {
    calls++;
    return handler();
  }
}

/// Màn dưới cùng, nút "Mở" đẩy [screen]. [watching] thì màn này cũng nghe ảnh như RD-63.
class _Home extends ConsumerWidget {
  const _Home(this.screen, {this.watching = false});
  final Widget screen;
  final bool watching;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (watching) ref.watch(destinationPhotosProvider);
    return Scaffold(
      body: TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
        child: const Text('Mở'),
      ),
    );
  }
}

Widget _tripInfo(List<Destination> places) => TripInfoScreen(
  initialDraft: TripDraft(
    destinations: places,
    start: DateTime(2027, 1, 10),
    end: DateTime(2027, 1, 15),
    budget: 12000000,
  ),
);

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  _Photos photos, {
  List<Destination>? catalog,
  Size size = const Size(400, 800),
  double scale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = AppState();
  addTearDown(state.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        destinationCatalogProvider.overrideWith((ref) async => catalog ?? _all),
        destinationPhotosRepositoryProvider.overrideWithValue(photos),
        destinationOrderRepositoryProvider.overrideWithValue(FakeDestinationOrderRepository()),
      ],
      retry: (_, _) => null,
      child: AppScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: home,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await settleImages(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await settleImages(tester);
}

Finder _info(String name) => find.byTooltip('Thông tin ảnh $name');
final _anyInfo = find.byIcon(AppIcons.info);

/// Ảnh đóng gói (`assets/photos`) đang vẽ.
final _bundled = find.byType(PlacePhoto);

/// Ảnh máy chủ đang vẽ, theo tên tác giả nằm trong địa chỉ giả.
Finder _server(String author, int width) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is ResizeImage &&
      ((w.image as ResizeImage).imageProvider as NetworkImage).url == destinationPhoto(author, width: width).url.toString(),
);

void main() {
  testWithPhotos('TC-T180-9 · AC-T180-1, 3 · thẻ hiện photos[0]; ⓘ mở tấm của đúng nơi đó', (tester) async {
    await _pump(tester, _tripInfo([_daNang, _hoiAn]), _Photos(() => Ok(_all)));

    expect(_server('Tác giả dn', 1920), findsOneWidget);
    expect(_server('Tác giả ha', 1920), findsOneWidget);
    expect(_bundled, findsNothing);

    await _tap(tester, _info('Hội An'));

    final sheet = find.byType(BottomSheet);
    expect(find.descendant(of: sheet, matching: find.text('Hội An')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('Tác giả ha')), findsOneWidget);
    expect(find.byType(WhereScreen), findsNothing);
  });

  testWithPhotos('bấm chỗ khác của thẻ vẫn mở Chọn điểm đến', (tester) async {
    await _pump(tester, _tripInfo([_daNang]), _Photos(() => Ok(_all)));

    await _tap(tester, find.text('Đà Nẵng'));

    expect(find.byType(WhereScreen), findsOneWidget);
  });

  testWithPhotos('TC-T180-12 · AC-T180-3, 5 · Chọn điểm đến: ⓘ mở tấm, không chọn nơi', (tester) async {
    await _pump(tester, WhereScreen(initial: [_daNang]), _Photos(() => Ok(_all)));
    expect(_server('Tác giả hue', 320), findsOneWidget);

    await _tap(tester, _info('Huế'));

    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Tác giả hue')), findsOneWidget);
    expect(tester.widgetList<AppChip>(find.byType(AppChip)).map((c) => c.label), ['Đà Nẵng']);

    // Dòng đã chọn: nút đứng trước số thứ tự.
    await _tap(tester, find.descendant(of: find.byType(BottomSheet), matching: find.byIcon(AppIcons.x)));
    final row = find.ancestor(of: _info('Đà Nẵng'), matching: find.byType(ListTile));
    final badge = find.descendant(of: row, matching: find.text('1'));
    expect(tester.getCenter(_info('Đà Nẵng')).dx, lessThan(tester.getCenter(badge).dx));
  });

  testWithPhotos('TC-T180-13 · AC-T180-5 · Thứ tự điểm đến: chạm ảnh nhỏ mở tấm, thứ tự giữ nguyên', (tester) async {
    await _pump(tester, DestinationOrderScreen(initial: [_daNang, _hoiAn]), _Photos(() => Ok(_all)));
    expect(_server('Tác giả ha', 320), findsOneWidget);

    await _tap(tester, _server('Tác giả ha', 320));

    expect(find.descendant(of: find.byType(BottomSheet), matching: find.text('Tác giả ha')), findsOneWidget);
    expect(tester.getTopLeft(find.text('Đà Nẵng')).dy, lessThan(tester.getTopLeft(find.text('Hội An').first).dy));
  });

  group('TC-T180-14 · AC-T180-2 · phiên chưa có ảnh: ảnh đóng gói, không ⓘ, không báo lỗi', () {
    void expectBundled(WidgetTester tester) {
      expect(_bundled, findsNWidgets(2));
      expect(_anyInfo, findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    }

    final never = Completer<Result<List<Destination>>>();
    final cases = <String, FutureOr<Result<List<Destination>>> Function()>{
      'đang tải danh mục': () => never.future,
      'photos rỗng': () => Ok([_place('dn', 'Đà Nẵng', photos: false), _place('ha', 'Hội An', photos: false)]),
      'máy chủ 500': () => const Err(ServerFailure()),
      'mất mạng': () => const Err(OfflineFailure()),
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      testWithPhotos(key, (tester) async {
        await _pump(tester, _tripInfo([_daNang, _hoiAn]), _Photos(value));
        expectBundled(tester);
      });
    }

    testWithPhotos('đang tải ảnh', (tester) async {
      await _pump(tester, _tripInfo([_daNang, _hoiAn]), _Photos(() => Ok(_all)));
      expectBundled(tester);
    }, status: null);

    testWithPhotos('ảnh tải lỗi', (tester) async {
      await _pump(tester, _tripInfo([_daNang, _hoiAn]), _Photos(() => Ok(_all)));
      expectBundled(tester);
    }, status: 400);
  });

  testWithPhotos('TC-T180-14 (b) · AC-T180-7 · đã tải ảnh rồi mất mạng, mở lại màn: vẫn ảnh máy chủ và ⓘ', (
    tester,
  ) async {
    final photos = _Photos(() => Ok(_all));
    await _pump(tester, _Home(_tripInfo([_daNang])), photos);
    await _tap(tester, find.text('Mở'));
    expect(_info('Đà Nẵng'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    photos.handler = () => const Err(OfflineFailure());
    setImageStatus(503);
    await _tap(tester, find.text('Mở'));

    expect(_server('Tác giả dn', 1920), findsOneWidget);
    expect(_info('Đà Nẵng'), findsOneWidget);
    expect(photos.calls, 1);
  });

  group('TC-T180-5b · AC-T180-7 · lượt trước lỗi', () {
    testWithPhotos('có mạng lại, mở Chọn điểm đến: gọi lại, danh sách và thẻ RD-31 đều có ảnh', (tester) async {
      final photos = _Photos(() => const Err(OfflineFailure()));
      await _pump(tester, _tripInfo([_daNang]), photos);
      expect(photos.calls, 1);
      photos.handler = () => Ok(_all);

      await _tap(tester, find.text('Đà Nẵng'));
      expect(photos.calls, 2);
      expect(_server('Tác giả hue', 320), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await settleImages(tester);
      expect(_server('Tác giả dn', 1920), findsOneWidget);
      expect(photos.calls, 2);
    });

    testWithPhotos('có mạng lại, mở Thứ tự điểm đến: gọi lại', (tester) async {
      final photos = _Photos(() => const Err(OfflineFailure()));
      await _pump(tester, _tripInfo([_daNang, _hoiAn]), photos);
      photos.handler = () => Ok(_all);

      await _tap(tester, find.text(L10n.destinationOrder));

      expect(photos.calls, 2);
      expect(_server('Tác giả ha', 320), findsOneWidget);
    });

    testWithPhotos('mở RD-31 trên một màn đang nghe ảnh lỗi: gọi lại đúng một lần', (tester) async {
      final photos = _Photos(() => const Err(OfflineFailure()));
      await _pump(tester, _Home(_tripInfo([_daNang]), watching: true), photos);
      expect(photos.calls, 1);

      await _tap(tester, find.text('Mở'));

      expect(photos.calls, 2);
    });

    testWithPhotos('vẫn mất mạng, cuộn hết danh sách: chỉ thêm đúng một lượt gọi', (tester) async {
      final photos = _Photos(() => const Err(OfflineFailure()));
      final many = [for (var i = 0; i < 40; i++) _place('n$i', 'Nơi $i')];
      await _pump(tester, _tripInfo([_daNang]), photos, catalog: many);

      await _tap(tester, find.text('Đà Nẵng'));
      await tester.scrollUntilVisible(
        find.text('Nơi 39'),
        400,
        scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)),
      );
      await settleImages(tester);

      expect(photos.calls, 2);
    });

    testWithPhotos('vẫn mất mạng, cuộn RD-31 xuống cuối rồi lên đầu nhiều lần: không gọi thêm', (tester) async {
      final photos = _Photos(() => const Err(OfflineFailure()));
      await _pump(tester, _tripInfo([_daNang, _hoiAn]), photos, size: const Size(360, 640), scale: 1.3);
      expect(photos.calls, 1);

      final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      for (var i = 0; i < 3; i++) {
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();
        expect(find.text('Hội An'), findsNothing, reason: 'dải thẻ phải ra khỏi khung thì ca này mới có nghĩa');
        position.jumpTo(0);
        await tester.pumpAndSettle();
        expect(find.text('Hội An'), findsOneWidget);
      }

      expect(photos.calls, 1);
    });

    testWithPhotos('chuyến chưa có nơi nào, mất mạng: tìm không ra rồi xoá chữ không gọi thêm', (tester) async {
      final photos = _Photos(() => const Err(OfflineFailure()));
      await _pump(tester, _tripInfo(const []), photos);
      await _tap(tester, find.text(L10n.chooseDestination));
      expect(photos.calls, 1);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Huế'), findsNothing);
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(find.text('Huế'), findsOneWidget);

      expect(photos.calls, 1);
    });
  });

  group('TC-T180-15 · 360dp, chữ 130%, năm nơi', () {
    final five = [
      _daNang,
      _hoiAn,
      _hue,
      _place('hcm', 'Thành phố Hồ Chí Minh', author: 'Nguyễn Hoàng ' * 5),
      _place('pq', 'Phú Quốc'),
    ];
    for (final (name, screen) in [
      ('RD-31', _tripInfo(five)),
      ('Chọn điểm đến', WhereScreen(initial: five)),
      ('Thứ tự điểm đến', DestinationOrderScreen(initial: five)),
    ]) {
      testWithPhotos('$name không tràn, nút ⓘ đủ 48dp, là nút riêng', (tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(tester, screen, _Photos(() => Ok(five)), catalog: five, size: const Size(360, 800), scale: 1.3);
        expect(tester.takeException(), isNull);

        final node = tester.getSemantics(find.bySemanticsLabel('Thông tin ảnh Đà Nẵng'));
        expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
        expect(node.rect.width, greaterThanOrEqualTo(48));
        expect(node.rect.height, greaterThanOrEqualTo(48));

        await _tap(tester, _info('Đà Nẵng'));
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });
    }
  });
}
