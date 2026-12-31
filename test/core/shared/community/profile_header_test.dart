// Đầu trang dùng chung của RD-36 và RD-08 (journal 2026-12-31-dau-trang-va-the-ve.md).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/shared/community/presentation/profile_header.dart';

import '../../../support/profile_count.dart';

Future<void> _pump(WidgetTester tester, Widget child, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(body: Align(alignment: Alignment.topLeft, child: child)),
  ));
}

Widget _identity({String? name = 'Hoài An', List<Widget> counts = const []}) => ProfileIdentity(
      avatar: const SizedBox.square(key: Key('ảnh'), dimension: ProfileIdentity.avatarSize),
      name: name,
      details: counts,
    );

void main() {
  testWidgets('dòng trên cùng là @tên người dùng; chưa đặt thì là tên hiển thị', (tester) async {
    await _pump(tester, const ProfileTitle(username: 'hoaian', name: 'Hoài An'));
    expect(find.text('@hoaian'), findsOneWidget);
    expect(find.text('Hoài An'), findsNothing);

    await _pump(tester, const ProfileTitle(name: 'Hoài An'));
    expect(find.text('Hoài An'), findsOneWidget);
  });

  testWidgets('có onEdit thì cả dòng là nút Sửa hồ sơ cao từ 48dp', (tester) async {
    var taps = 0;
    final semantics = tester.ensureSemantics();
    await _pump(tester, ProfileTitle(username: 'hoaian', onEdit: () => taps++, editLabel: 'Sửa hồ sơ'));

    await tester.tap(find.text('@hoaian'));
    await tester.tap(find.byIcon(Icons.edit_outlined));
    expect(taps, 2);
    expect(tester.getSize(find.byType(InkWell)).height, greaterThanOrEqualTo(48));
    expect(
      tester.getSemantics(find.byType(ProfileTitle)),
      isSemantics(label: '@hoaian, Sửa hồ sơ', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('không có onEdit thì không có bút', (tester) async {
    await _pump(tester, const ProfileTitle(username: 'minhanh'));
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('@tên dài thì nhỏ chữ, xuống dòng, không cắt', (tester) async {
    double sizeOf(String text) => tester.widget<Text>(find.text(text)).style!.fontSize!;

    await _pump(tester, const SizedBox(width: 190, child: ProfileTitle(username: 'hoaian')));
    final short = sizeOf('@hoaian');
    final oneLine = tester.getSize(find.text('@hoaian')).height;

    const long = '@nguyenthihoaian_dulich_vietnam';
    await _pump(tester, SizedBox(width: 190, child: ProfileTitle(username: long.substring(1))), textScale: 1.3);
    expect(sizeOf(long), lessThan(short));
    expect(tester.getSize(find.text(long)).height, greaterThan(oneLine));
    expect(tester.widget<Text>(find.text(long)).maxLines, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tên cạnh ảnh, số nằm dưới tên, chữ nằm dưới số', (tester) async {
    await _pump(tester, _identity(counts: const [ProfileCount(value: 12, unit: 'người theo dõi')]));

    expect(tester.getTopLeft(find.text('Hoài An')).dx, greaterThan(tester.getTopRight(find.byKey(const Key('ảnh'))).dx));
    expect(tester.getTopLeft(find.text('12')).dy, greaterThanOrEqualTo(tester.getBottomLeft(find.text('Hoài An')).dy));
    expect(tester.getTopLeft(find.text('người theo dõi')).dy, greaterThanOrEqualTo(tester.getBottomLeft(find.text('12')).dy));
  });

  testWidgets('số chạm được: đọc đủ câu, là nút, cao từ 48dp', (tester) async {
    var taps = 0;
    final semantics = tester.ensureSemantics();
    await _pump(tester, _identity(counts: [ProfileCount(value: 0, unit: 'đang theo dõi', onTap: () => taps++)]));

    final count = findProfileCount('0 đang theo dõi');
    await tester.tap(count);
    expect(taps, 1);
    expect(tester.getSize(count).height, greaterThanOrEqualTo(48));
    expect(tester.getSemantics(count), isSemantics(label: '0 đang theo dõi', isButton: true, hasTapAction: true));
    semantics.dispose();
  });

  testWidgets('rộng 360dp, chữ 130%, tên dài: không tràn', (tester) async {
    await _pump(
      tester,
      _identity(
        name: 'Nguyễn Thị Hoài An Của Gia Đình Mê Du Lịch Miền Trung',
        counts: const [
          ProfileCount(value: 128000, unit: 'người theo dõi'),
          ProfileCount(value: 2800, unit: 'đang theo dõi'),
        ],
      ),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });
}
