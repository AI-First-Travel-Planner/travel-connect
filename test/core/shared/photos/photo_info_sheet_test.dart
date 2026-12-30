// TASK-180 · TC-T180-10, 11, 15: nút ⓘ và tấm "Thông tin ảnh" dùng chung. Tấm ở RD-06 kiểm ở
// place_photo_gallery_test.dart.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_colors.dart';
import 'package:travel_connect/core/design_system/tokens/app_icons.dart';
import 'package:travel_connect/core/design_system/tokens/app_overlay.dart';
import 'package:travel_connect/core/links/external_link_opener.dart';
import 'package:travel_connect/core/models/models.dart';
import 'package:travel_connect/core/shared/photos/photo_info_sheet.dart';

import '../../../support/fake_place_repository.dart';

final _license = Uri.parse('https://creativecommons.org/licenses/by-sa/4.0');
final _source = Uri.parse('https://commons.wikimedia.org/wiki/File:A.jpg');

DestinationPhoto _photo({String author = 'Lan', String? license = 'CC BY-SA 4.0', Uri? licenseUrl, Uri? sourceUrl}) =>
    DestinationPhoto(
      url: Uri.parse('https://img.example.test/a.jpg?sig=1'),
      width: 1200,
      height: 800,
      author: author,
      license: license,
      licenseUrl: licenseUrl,
      sourceUrl: sourceUrl,
    );

Future<void> _pump(
  WidgetTester tester,
  Widget button, {
  FakeLinkOpener? links,
  Size size = const Size(400, 800),
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = size * 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [externalLinkOpenerProvider.overrideWithValue(links ?? FakeLinkOpener())],
      child: MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(body: Center(child: button)),
      ),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final _button = find.byType(PhotoInfoButton);

void main() {
  testWidgets('TC-T180-10 · AC-T180-4 · hai liên kết: đóng tấm, mở đúng địa chỉ', (tester) async {
    final links = FakeLinkOpener();
    await _pump(
      tester,
      PhotoInfoButton(photo: _photo(licenseUrl: _license, sourceUrl: _source), placeName: 'Đà Nẵng'),
      links: links,
    );

    await _tap(tester, _button);
    expect(find.text('Thông tin ảnh'), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(find.text('Lan'), findsOneWidget);
    expect(find.text('CC BY-SA 4.0'), findsOneWidget);

    await _tap(tester, find.text('Giấy phép'));
    expect(find.text('Thông tin ảnh'), findsNothing);
    expect(links.opened, [_license]);

    await _tap(tester, _button);
    await _tap(tester, find.text('Xem ảnh gốc'));
    expect(find.text('Thông tin ảnh'), findsNothing);
    expect(links.opened, [_license, _source]);
    expect(find.text('Không mở được trang này.'), findsNothing);
  });

  testWidgets('TC-T180-10 (b) · AC-T180-4 · không mở được liên kết thì báo', (tester) async {
    await _pump(
      tester,
      PhotoInfoButton(photo: _photo(sourceUrl: _source), placeName: 'Đà Nẵng'),
      links: FakeLinkOpener()..result = false,
    );

    await _tap(tester, _button);
    await _tap(tester, find.text('Xem ảnh gốc'));

    expect(find.text('Không mở được trang này.'), findsOneWidget);
  });

  testWidgets('TC-T180-11 · không giấy phép, không liên kết: chỉ có tên nơi và tác giả', (tester) async {
    await _pump(tester, PhotoInfoButton(photo: _photo(license: null), placeName: 'Đà Nẵng'));

    await _tap(tester, _button);

    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(find.text('Tác giả'), findsOneWidget);
    expect(find.text('Lan'), findsOneWidget);
    expect(find.text('Giấy phép'), findsNothing);
    expect(find.text('Xem ảnh gốc'), findsNothing);
  });

  testWidgets('TC-T180-15 · nút 48dp, nhãn đọc có tên nơi, ba dạng nút đúng bản vẽ', (tester) async {
    final semantics = tester.ensureSemantics();
    void expectButton() {
      final node = tester.getSemantics(find.bySemanticsLabel('Thông tin ảnh Đà Nẵng'));
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
      expect(node.rect.width, greaterThanOrEqualTo(48));
      expect(node.rect.height, greaterThanOrEqualTo(48));
      expect(find.byTooltip('Thông tin ảnh Đà Nẵng'), findsOneWidget);
    }

    Finder circle(double size) => find.descendant(
      of: _button,
      matching: find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints == BoxConstraints.tight(Size.square(size)) &&
            w.decoration == BoxDecoration(color: AppOverlay.photoWhite, shape: BoxShape.circle),
      ),
    );
    Icon icon() => tester.widget<Icon>(find.byIcon(AppIcons.info));

    await _pump(tester, PhotoInfoButton(photo: _photo(), placeName: 'Đà Nẵng'));
    expectButton();
    expect(circle(32), findsOneWidget);
    expect((icon().size, icon().color), (18, AppOverlay.photoInk));

    await _pump(tester, PhotoInfoButton.plain(photo: _photo(), placeName: 'Đà Nẵng'));
    expectButton();
    expect(circle(32), findsNothing);
    expect(icon().color, AppColors.textSecondary);

    await _pump(
      tester,
      PhotoInfoButton.thumb(photo: _photo(), placeName: 'Đà Nẵng', child: const SizedBox.square(dimension: 56)),
    );
    expectButton();
    expect(tester.getSize(_button), const Size.square(56));
    expect(circle(20), findsOneWidget);
    expect(icon().size, 14);
    expect(tester.getBottomRight(circle(20)), tester.getBottomRight(_button));
    semantics.dispose();
  });

  testWidgets('TC-T180-15 (b) · 360dp, chữ 130%, tác giả 60 ký tự: tấm không tràn', (tester) async {
    await _pump(
      tester,
      PhotoInfoButton(
        photo: _photo(author: 'Nguyễn Hoàng ' * 5, licenseUrl: _license, sourceUrl: _source),
        placeName: 'Thành phố Hồ Chí Minh và vùng lân cận',
      ),
      size: const Size(360, 640),
      scale: 1.3,
    );

    await _tap(tester, _button);

    expect(find.text('Thông tin ảnh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
