// TASK-178 · TC-T178-4 → 8, 13: lưới ảnh trong máy và tấm giải thích quyền xem ảnh.
// TASK-190 · TC-T190-12, 13, 20: chế độ chọn nhiều.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/media/image_source_client.dart';
import 'package:travel_connect/core/media/photo_library.dart';
import 'package:travel_connect/core/shared/media/presentation/media_permission_sheet.dart';
import 'package:travel_connect/core/shared/media/presentation/photo_grid_sheet.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';

import '../../../support/fake_image_source.dart';
import '../../../support/fake_photo_library.dart';

const _emptyHint = 'Chụp một tấm để dùng làm ảnh đại diện.';
const _camera = 'Chụp ảnh';
const _more = 'Chọn thêm';
const _retry = 'Thử lại';
const _openPicker = 'Mở trình chọn ảnh';
const _noPhotos = 'Chưa có ảnh nào trong máy';
const _readFailed = 'Không đọc được ảnh trong máy';
const _max = 'Mỗi bài tối đa 6 ảnh.';
const _unusable = 'Ảnh này không dùng được ở đây. Hãy chọn lại ảnh.';

/// Kết quả các lần tấm đóng; đóng không chọn là `null`.
final _results = <PhotoGridResult?>[];
final _multiResults = <PhotoMultiGridResult?>[];

Future<void> _host(
  WidgetTester tester, {
  FakePhotoLibrary? library,
  FakeImageSource? source,
  double textScale = 1,
  int limit = 6,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  _results.clear();
  _multiResults.clear();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        photoLibraryProvider.overrideWithValue(library ?? FakePhotoLibrary()),
        imageSourceClientProvider.overrideWithValue(source ?? FakeImageSource()),
      ],
      retry: (_, _) => null,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () async => _results.add(await showPhotoGridSheet(context, emptyHint: _emptyHint)),
                  child: const Text('mở lưới'),
                ),
                TextButton(
                  onPressed: () async => _multiResults.add(
                    await showPhotoMultiGridSheet(context, emptyHint: _emptyHint, limit: limit, limitMessage: _max),
                  ),
                  child: const Text('mở chọn nhiều'),
                ),
                TextButton(onPressed: () => showPhotosPermissionSheet(context), child: const Text('mở giải thích')),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester, FakePhotoLibrary library, {FakeImageSource? source, double textScale = 1}) async {
  await _host(tester, library: library, source: source, textScale: textScale);
  await tester.tap(find.text('mở lưới'));
  await tester.pumpAndSettle();
}

Future<void> _openMulti(
  WidgetTester tester,
  FakePhotoLibrary library, {
  int limit = 6,
  FakeImageSource? source,
  double textScale = 1,
}) async {
  await _host(tester, library: library, source: source, textScale: textScale, limit: limit);
  await tester.tap(find.text('mở chọn nhiều'));
  await tester.pumpAndSettle();
}

/// Bấm ảnh thứ [number], đếm từ 1.
Future<void> _tapPhoto(WidgetTester tester, int number) async {
  await tester.tap(_photo(number - 1));
  await tester.pump();
}

final _closeButton = find.widgetWithIcon(IconButton, AppIcons.x);
Finder _photo(int i) => find.byKey(ValueKey('p$i'));
Finder _button(String label) => find.ancestor(of: find.text(label), matching: find.byType(AppButton));

ScrollPosition _position(WidgetTester tester) => tester
    .state<ScrollableState>(find.descendant(of: find.byType(GridView), matching: find.byType(Scrollable)))
    .position;

Future<void> _toEnd(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    final position = _position(tester);
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
  }
}

/// Thứ tự ảnh đang có, đọc qua nhãn "Ảnh {i}" của từng ô khi cuộn từ đầu tới cuối.
Future<List<String>> _idsInOrder(WidgetTester tester) async {
  final ids = <String>[];
  _position(tester).jumpTo(0);
  await tester.pumpAndSettle();
  while (true) {
    for (final element in find.byWidgetPredicate((w) => w is PhotoTile).evaluate()) {
      final id = (element.widget as PhotoTile).photo.id;
      if (!ids.contains(id)) ids.add(id);
    }
    final position = _position(tester);
    if (position.pixels >= position.maxScrollExtent) return ids;
    position.jumpTo((position.pixels + 300).clamp(0, position.maxScrollExtent));
    await tester.pumpAndSettle();
  }
}

Future<void> _closeSheet(WidgetTester tester) async {
  await tester.tap(_closeButton);
  await tester.pumpAndSettle();
}

void main() {
  group('TC-T178-4 · đọc và cuộn', () {
    testWidgets('đang tải: ô giữ chỗ, ô Chụp ảnh bấm được', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..readGates.add(Completer());
      final gate = library.readGates.single!;
      final handle = tester.ensureSemantics();
      await _open(tester, library);
      expect(find.bySemanticsLabel('Đang tải ảnh trong máy'), findsOneWidget);
      expect(find.byType(PhotoTile), findsNothing);
      expect(find.text(_noPhotos), findsNothing);
      await tester.tap(find.text(_camera));
      await tester.pumpAndSettle();
      expect(_results.single, isA<PhotoGridCamera>());
      gate.complete();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('130 ảnh: ba trang, không trùng, đúng thứ tự, mỗi ô đọc "Ảnh {i}"', (tester) async {
      final handle = tester.ensureSemantics();
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 130);
      await _open(tester, library);
      expect(library.reads, [0], reason: 'chưa cuộn thì chưa tải trang sau');
      expect(find.bySemanticsLabel('Ảnh 1'), findsOneWidget);
      await _toEnd(tester);
      expect(library.reads, [0, 1, 2]);
      expect(await _idsInOrder(tester), [for (var i = 0; i < 130; i++) 'p$i']);
      expect(library.reads, [0, 1, 2]);
      handle.dispose();
    });

    testWidgets('trang đầu chỉ trả 58 ảnh vì hai tệp đã mất: vẫn tải trang sau', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 70)..missing.addAll(['p3', 'p7']);
      await _open(tester, library);
      await _toEnd(tester);
      expect(library.reads, [0, 1]);
      expect(await _idsInOrder(tester), hasLength(68));
    });

    testWidgets('cả trang đầu mất tệp: tự tải trang sau, không báo rỗng', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 62)
        ..missing.addAll([for (var i = 0; i < 60; i++) 'p$i']);
      await _open(tester, library);
      expect(library.reads, [0, 1]);
      expect(find.byType(PhotoTile), findsNWidgets(2));
      expect(find.text(_noPhotos), findsNothing);
    });

    testWidgets('có ảnh mới chen vào giữa hai trang: ảnh không hiện hai lần', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 80);
      await _open(tester, library);
      library.photos = [const LibraryPhoto('mới'), ...library.photos];
      await _toEnd(tester);
      expect(await _idsInOrder(tester), [for (var i = 0; i < 80; i++) 'p$i']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('máy không có ảnh: câu rỗng và nút Chụp ảnh', (tester) async {
      await _open(tester, FakePhotoLibrary(level: PhotoAccess.all));
      expect(find.text(_noPhotos), findsOneWidget);
      expect(find.text(_emptyHint), findsOneWidget);
      await tester.tap(_button(_camera));
      await tester.pumpAndSettle();
      expect(_results.single, isA<PhotoGridCamera>());
    });

    testWidgets('một ảnh nhỏ không đọc được: ô xám, vẫn chạm được', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 2)..brokenThumbnails.add('p1');
      await _open(tester, library);
      expect(find.descendant(of: _photo(0), matching: find.byType(Image)), findsOneWidget);
      expect(find.descendant(of: _photo(1), matching: find.byType(Image)), findsNothing);
      await tester.tap(_photo(1));
      await tester.pumpAndSettle();
      expect((_results.single as PhotoGridPicked).path, '/dcim/p1.jpg');
    });
  });

  group('TC-T178-5 · lỗi đọc', () {
    testWidgets('trang đầu lỗi rồi Thử lại thì có lưới', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..failReads = 1;
      await _open(tester, library);
      expect(find.text(_readFailed), findsOneWidget);
      expect(find.text('Thử lại, hoặc chọn bằng trình chọn ảnh của điện thoại.'), findsOneWidget);
      await tester.tap(find.text(_retry));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoTile), findsNWidgets(3));
      expect(find.text(_readFailed), findsNothing);
    });

    testWidgets('trang hai lỗi: ảnh trang đầu còn, ô cuối Thử lại', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 70);
      await _open(tester, library);
      library.failReads = 1;
      await _toEnd(tester);
      expect(library.reads, [0, 1], reason: 'lỗi thì chờ người dùng, không tự đọc lại');
      expect(find.text(_readFailed), findsNothing);
      expect(_photo(59), findsOneWidget);
      await tester.tap(find.text(_retry));
      await tester.pumpAndSettle();
      await _toEnd(tester);
      expect(library.reads, [0, 1, 1]);
      expect(_photo(69), findsOneWidget);
      expect(find.text(_retry), findsNothing);
    });

    testWidgets('Mở trình chọn ảnh', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..failReads = 1;
      await _open(tester, library);
      await tester.tap(find.text(_openPicker));
      await tester.pumpAndSettle();
      expect(_results.single, isA<PhotoGridSystemPicker>());
      expect((library.clears, library.denials), (1, 0));
    });
  });

  group('TC-T178-6 · chỉ một số ảnh', () {
    testWidgets('4 ảnh, Chọn thêm thành 6', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.limited, count: 4);
      library.onSelectMore = () => library.photos = samplePhotos(6);
      await _open(tester, library);
      expect(find.text('Bạn đang cho app xem 4 ảnh.'), findsOneWidget);
      await tester.tap(find.text(_more));
      await tester.pumpAndSettle();
      expect(library.selections, 1);
      expect(find.text('Bạn đang cho app xem 6 ảnh.'), findsOneWidget);
      expect(find.byType(PhotoTile), findsNWidgets(6));
    });

    testWidgets('chạm đúp Chọn thêm chỉ mở một hộp; đang đọc lại thì câu đếm và nút không biến mất', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.limited, count: 4)..selectGate = Completer();
      await _open(tester, library);
      await tester.tap(find.text(_more));
      await tester.tap(find.text(_more));
      expect(library.selections, 1);
      final reading = Completer<void>();
      library.readGates.add(reading);
      library.selectGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PhotoTile), findsNothing);
      expect(find.text(_more), findsOneWidget);
      reading.complete();
      await tester.pumpAndSettle();
      expect(find.byType(PhotoTile), findsNWidgets(4));
    });

    testWidgets('còn 0 ảnh: câu, nút Chọn thêm và ô Chụp ảnh, không phải trạng thái rỗng', (tester) async {
      await _open(tester, FakePhotoLibrary(level: PhotoAccess.limited));
      expect(find.text('Bạn đang cho app xem 0 ảnh.'), findsOneWidget);
      expect(find.text(_more), findsOneWidget);
      expect(find.text(_camera), findsOneWidget);
      expect(find.text(_noPhotos), findsNothing);
    });

    testWidgets('chuyển sang cho xem tất cả thì bỏ câu đếm', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.limited, count: 1);
      library.onSelectMore = () => library
        ..level = PhotoAccess.all
        ..photos = samplePhotos(5);
      await _open(tester, library);
      await tester.tap(find.text(_more));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoTile), findsNWidgets(5));
      expect(find.text(_more), findsNothing);
    });
  });

  group('TC-T178-7 · chọn ảnh, đóng tấm, dọn cache', () {
    testWidgets('chạm ảnh: trả đường dẫn, tấm không dọn cache', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3);
      await _open(tester, library);
      await tester.tap(_photo(2));
      await tester.pumpAndSettle();
      expect((_results.single as PhotoGridPicked).path, '/dcim/p2.jpg');
      expect(library.clears, 0);
    });

    testWidgets('chạm nhanh hai ảnh: chỉ ảnh đầu', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..pathGate = Completer();
      await _open(tester, library);
      await tester.tap(_photo(0));
      await tester.tap(_photo(1));
      library.pathGate!.complete();
      await tester.pumpAndSettle();
      expect(library.pathReads, ['p0']);
      expect((_results.single as PhotoGridPicked).path, '/dcim/p0.jpg');
    });

    testWidgets('ảnh không có đường dẫn: ở lại, có câu báo, chọn ảnh khác được', (tester) async {
      final handle = tester.ensureSemantics();
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..withoutPath.add('p0');
      await _open(tester, library);
      await tester.tap(_photo(0));
      await tester.pumpAndSettle();
      expect(find.text(_unusable), findsOneWidget);
      expect(tester.getSemantics(find.text(_unusable)), isSemantics(isLiveRegion: true));
      expect(_results, isEmpty);
      await tester.tap(_photo(1));
      await tester.pumpAndSettle();
      expect((_results.single as PhotoGridPicked).path, '/dcim/p1.jpg');
      handle.dispose();
    });

    testWidgets('ô Chụp ảnh: trả kèm mức quyền máy ảnh, dọn một lần, chạm đúp chỉ đọc quyền một lần', (tester) async {
      for (final granted in [true, false]) {
        final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3);
        final source = FakeImageSource()
          ..cameraGranted = granted
          ..permissionGate = Completer();
        await _open(tester, library, source: source);
        await tester.tap(find.text(_camera));
        await tester.tap(find.text(_camera));
        source.permissionGate!.complete();
        await tester.pumpAndSettle();
        expect((_results.single as PhotoGridCamera).hasPermission, granted);
        expect((library.clears, source.permissionReads), (1, 1));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('đóng tấm không chọn: dọn một lần', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3);
      await _open(tester, library);
      await _closeSheet(tester);
      expect(_results.single, isNull);
      expect(library.clears, 1);
    });

    testWidgets('đóng tấm khi đang lấy đường dẫn: không trả ảnh, có đường dẫn rồi mới dọn', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..pathGate = Completer();
      await _open(tester, library);
      await tester.tap(_photo(0));
      await tester.pump();
      await _closeSheet(tester);
      expect(library.clears, 0);
      library.pathGate!.complete();
      await tester.pumpAndSettle();
      expect(_results.single, isNull);
      expect(library.clears, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('màn khác đè lên khi đang lấy đường dẫn: không đóng nhầm màn đó, quay lại chọn được', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..pathGate = Completer();
      await _open(tester, library);
      await tester.tap(_photo(0));
      await tester.pump();
      final navigator = Navigator.of(tester.element(find.byType(GridView)));
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn đè'))));
      await tester.pumpAndSettle();
      library.pathGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('màn đè'), findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(_results, isEmpty);
      await tester.tap(_photo(1));
      await tester.pumpAndSettle();
      expect((_results.single as PhotoGridPicked).path, '/dcim/p1.jpg');
    });
  });

  group('§6 mục 6 · dọn cache khi còn việc dở', () {
    PhotoCache cacheOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.text('mở lưới'))).read(photoCacheProvider);

    testWidgets('lượt làm sạch cũ xong khi đang lấy đường dẫn ảnh mới: không xoá mất tệp đang chép', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..pathGate = Completer();
      await _open(tester, library);
      final cache = cacheOf(tester)..hold();
      await tester.tap(_photo(0));
      await tester.pump();
      cache
        ..clear()
        ..release();
      expect(library.clears, 0);

      library.pathGate!.complete();
      await tester.pumpAndSettle();
      expect((_results.single as PhotoGridPicked).path, '/dcim/p0.jpg');
      expect(library.clears, 0, reason: 'nơi nhận ảnh thả sau khi làm sạch');
      cache.release();
      expect(library.clears, 1);
    });

    testWidgets('đóng tấm khi ảnh nhỏ còn đang đọc: đọc xong mới dọn, để ảnh nhỏ không nằm lại', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..thumbnailGate = Completer();
      await _open(tester, library);
      await _closeSheet(tester);
      expect(library.clears, 0);
      library.thumbnailGate!.complete();
      await tester.pumpAndSettle();
      expect(library.clears, 1);
    });

    testWidgets('ảnh không có đường dẫn: tấm còn mở thì chưa dọn, đóng mới dọn', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..withoutPath.add('p0');
      await _open(tester, library);
      await tester.tap(_photo(0));
      await tester.pumpAndSettle();
      expect(library.clears, 0);
      await _closeSheet(tester);
      expect(library.clears, 1);
    });
  });

  group('TC-T178-8 · lượt cũ, mất quyền', () {
    testWidgets('mất quyền khi màn khác đang đè: không đóng nhầm màn đó, quay lại có lối ra', (tester) async {
      final gate = Completer<void>();
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..accessGate = gate;
      await _open(tester, library);
      final navigator = Navigator.of(tester.element(find.byType(GridView)));
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('màn đè'))));
      await tester.pumpAndSettle();
      library.level = PhotoAccess.denied;
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('màn đè'), findsOneWidget);
      expect(_results, isEmpty);

      navigator.pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text(_retry));
      await tester.pumpAndSettle();
      expect(_results.single, isA<PhotoGridSystemPicker>());
    });

    testWidgets('trang đọc dở về sau Chọn thêm: không ghi đè danh sách mới', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.limited, count: 70);
      final late = Completer<void>();
      library.readGates.addAll([null, late]);
      library.onSelectMore = () => library.photos = [const LibraryPhoto('x1'), const LibraryPhoto('x2')];
      await _open(tester, library);
      await _toEnd(tester);
      expect(library.reads, [0, 1]);
      await tester.tap(find.text(_more));
      await tester.pumpAndSettle();
      expect(find.text('Bạn đang cho app xem 2 ảnh.'), findsOneWidget);
      late.complete();
      await tester.pumpAndSettle();
      expect(find.text('Bạn đang cho app xem 2 ảnh.'), findsOneWidget);
      expect(await _idsInOrder(tester), ['x1', 'x2']);
    });

    void expectSystemPicker(FakePhotoLibrary library) {
      expect(_results.single, isA<PhotoGridSystemPicker>());
      expect((library.denials, library.clears), (1, 1));
      expect(find.text(_noPhotos), findsNothing);
    }

    testWidgets('hết quyền sau Chọn thêm: ghi cờ, sang trình chọn ảnh', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.limited, count: 4);
      library.onSelectMore = () => library
        ..level = PhotoAccess.notAsked
        ..photos = [];
      await _open(tester, library);
      await tester.tap(find.text(_more));
      await tester.pumpAndSettle();
      expectSystemPicker(library);
      expect(library.reads, [0]);
    });

    testWidgets('hết quyền khi tải trang sau: ghi cờ, sang trình chọn ảnh', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 70);
      await _open(tester, library);
      library.level = PhotoAccess.denied;
      final position = _position(tester);
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expectSystemPicker(library);
    });
  });

  group('TC-T178-13 · 360 × 780, chữ 130%', () {
    void expectFits(WidgetTester tester, List<Finder> targets) {
      expect(tester.takeException(), isNull);
      for (final target in targets) {
        final rect = tester.getRect(target);
        expect(rect.height, greaterThanOrEqualTo(48), reason: '$target');
        expect(rect.width, greaterThanOrEqualTo(48), reason: '$target');
        expect(rect.bottom, lessThanOrEqualTo(780), reason: '$target');
        expect(rect.right, lessThanOrEqualTo(360), reason: '$target');
      }
    }

    testWidgets('tấm giải thích', (tester) async {
      await _host(tester, textScale: 1.3);
      await tester.tap(find.text('mở giải thích'));
      await tester.pumpAndSettle();
      expect(find.text('Cho phép xem ảnh'), findsOneWidget);
      expect(
        find.text(
          'Travel Connect cần quyền xem ảnh để hiện ảnh trong máy ngay tại đây. Chỉ ảnh bạn chọn mới được tải lên.',
        ),
        findsOneWidget,
      );
      expectFits(tester, [_button('Tiếp tục'), _button('Chọn ảnh mà không cấp quyền')]);
    });

    testWidgets('lưới có câu đếm', (tester) async {
      await _open(tester, FakePhotoLibrary(level: PhotoAccess.limited, count: 9), textScale: 1.3);
      final more = find.ancestor(of: find.text(_more), matching: find.byType(TextButton));
      expectFits(tester, [_photo(0), more, _closeButton]);
      final camera = tester.getRect(find.byType(CameraTile));
      final label = tester.getRect(find.text(_camera));
      expect(camera.contains(label.topLeft) && camera.contains(label.bottomRight), isTrue);
    });

    testWidgets('lỗi đọc và máy không có ảnh', (tester) async {
      await _open(tester, FakePhotoLibrary(level: PhotoAccess.all)..failReads = 1, textScale: 1.3);
      expectFits(tester, [_button(_retry), _button(_openPicker)]);
      await tester.tap(find.text(_retry));
      await tester.pumpAndSettle();
      expectFits(tester, [_button(_camera)]);
    });

    testWidgets('ô Thử lại của trang sau', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 61);
      await _open(tester, library, textScale: 1.3);
      library.failReads = 1;
      await _toEnd(tester);
      expectFits(tester, [find.ancestor(of: find.text(_retry), matching: find.byType(TextButton))]);
    });
  });

  group('TASK-190 · chọn nhiều', () {
    testWidgets('TC-T190-12: đánh số theo thứ tự bấm, đủ thì báo, trả đúng thứ tự', (tester) async {
      final handle = tester.ensureSemantics();
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 9);
      await _openMulti(tester, library, limit: 2);
      expect(find.byType(CameraTile), findsNothing);
      expect(find.text('Còn chọn được 2 ảnh'), findsOneWidget);
      expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull);

      await _tapPhoto(tester, 5);
      await _tapPhoto(tester, 3);
      expect(find.text(_max), findsNothing);
      await _tapPhoto(tester, 1);
      expect(find.bySemanticsLabel('Ảnh 5, đã chọn, thứ 1'), findsOneWidget);
      expect(find.bySemanticsLabel('Ảnh 3, đã chọn, thứ 2'), findsOneWidget);
      expect(find.bySemanticsLabel('Ảnh 1'), findsOneWidget);
      expect(find.text(_max), findsOneWidget);
      expect(find.text('Còn chọn được 0 ảnh'), findsOneWidget);

      await tester.tap(find.text('Thêm 2 ảnh'));
      await tester.pumpAndSettle();
      expect((_multiResults.single as PhotoMultiPicked).paths, ['/dcim/p4.jpg', '/dcim/p2.jpg']);
      expect(library.clears, 0, reason: 'nơi nhận ảnh dọn sau khi làm sạch');
      handle.dispose();
    });

    testWidgets('TC-T190-13: bấm lại ảnh số 1 thì bỏ, ảnh còn lại thành số 1', (tester) async {
      final handle = tester.ensureSemantics();
      await _openMulti(tester, FakePhotoLibrary(level: PhotoAccess.all, count: 9), limit: 2);
      await _tapPhoto(tester, 5);
      await _tapPhoto(tester, 3);
      await _tapPhoto(tester, 1);
      await _tapPhoto(tester, 5);
      expect(find.bySemanticsLabel('Ảnh 5'), findsOneWidget);
      expect(find.bySemanticsLabel('Ảnh 3, đã chọn, thứ 1'), findsOneWidget);
      expect(find.text(_max), findsNothing);
      expect(find.text('Thêm 1 ảnh'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('TC-T190-20: một ảnh không lấy được tệp thì ở lại lưới, bỏ đúng ảnh đó', (tester) async {
      final handle = tester.ensureSemantics();
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 9)..withoutPath.add('p1');
      await _openMulti(tester, library);
      for (final number in [1, 2, 3]) {
        await _tapPhoto(tester, number);
      }
      await tester.tap(find.text('Thêm 3 ảnh'));
      await tester.pumpAndSettle();
      expect(_multiResults, isEmpty);
      expect(find.text(_unusable), findsOneWidget);
      expect(find.bySemanticsLabel('Ảnh 1, đã chọn, thứ 1'), findsOneWidget);
      expect(find.bySemanticsLabel('Ảnh 2'), findsOneWidget);
      expect(find.bySemanticsLabel('Ảnh 3, đã chọn, thứ 2'), findsOneWidget);

      await tester.tap(find.text('Thêm 2 ảnh'));
      await tester.pumpAndSettle();
      expect((_multiResults.single as PhotoMultiPicked).paths, ['/dcim/p0.jpg', '/dcim/p2.jpg']);
      handle.dispose();
    });

    testWidgets('Chọn thêm làm mất quyền xem một ảnh đang chọn: chỉ bỏ ảnh đó, nhường chỗ cho ảnh khác', (tester) async {
      final library = FakePhotoLibrary(level: PhotoAccess.limited, count: 4);
      // p2 chỉ rời trang đã đọc, vẫn lấy được tệp.
      library.onSelectMore = () {
        library.withoutPath.add('p0');
        library.photos = const [LibraryPhoto('p1'), LibraryPhoto('p3')];
      };
      await _openMulti(tester, library, limit: 2);
      for (final number in [1, 3, 4]) {
        await _tapPhoto(tester, number);
      }
      expect(find.text(_max), findsOneWidget);
      await tester.tap(find.text(_more));
      await tester.pumpAndSettle();
      expect(find.text('Thêm 1 ảnh'), findsOneWidget);
      expect(find.text(_max), findsNothing);
      expect(find.text(_unusable), findsNothing);
      expect(library.clears, 0);

      await _tapPhoto(tester, 4);
      await tester.tap(find.text('Thêm 2 ảnh'));
      await tester.pumpAndSettle();
      expect((_multiResults.single as PhotoMultiPicked).paths, ['/dcim/p2.jpg', '/dcim/p3.jpg']);
    });

    testWidgets('đóng tấm lúc đang lấy tệp: không trả ảnh, cache được dọn', (tester) async {
      final gate = Completer<void>();
      final library = FakePhotoLibrary(level: PhotoAccess.all, count: 3)..pathGate = gate;
      await _openMulti(tester, library);
      await _tapPhoto(tester, 1);
      await tester.tap(find.text('Thêm 1 ảnh'));
      await tester.pump();
      await _tapPhoto(tester, 2);
      await tester.tap(_closeButton);
      await tester.pump(const Duration(seconds: 1));
      expect(library.clears, 0);
      gate.complete();
      await tester.pumpAndSettle();
      expect(_multiResults, [null]);
      expect(library.pathReads, ['p0']);
      expect(library.clears, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('hết quyền thì mở trình chọn; máy không có ảnh vẫn có nút Chụp ảnh', (tester) async {
      await _openMulti(tester, FakePhotoLibrary());
      expect(_multiResults.single, isA<PhotoMultiSystemPicker>());

      await _openMulti(tester, FakePhotoLibrary(level: PhotoAccess.all), source: FakeImageSource()..cameraGranted = false);
      expect(find.text(_noPhotos), findsOneWidget);
      expect(find.textContaining('Thêm'), findsNothing);
      await tester.tap(_button(_camera));
      await tester.pumpAndSettle();
      expect((_multiResults.single as PhotoMultiCamera).hasPermission, isFalse);
    });

    testWidgets('360 × 780, chữ 130%: nút Thêm nằm trong màn, đủ 48dp', (tester) async {
      await _openMulti(tester, FakePhotoLibrary(level: PhotoAccess.limited, count: 30), textScale: 1.3);
      await _tapPhoto(tester, 1);
      expect(tester.takeException(), isNull);
      final rect = tester.getRect(_button('Thêm 1 ảnh'));
      expect(rect.height, greaterThanOrEqualTo(48));
      expect(rect.bottom, lessThanOrEqualTo(780));
    });
  });
}
