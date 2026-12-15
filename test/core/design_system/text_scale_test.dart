// TASK-001 · TC-06 — cỡ chữ hệ thống 130% không tràn bố cục trong khung 360 dp (NFR-AP-04).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/design_system/app_theme.dart';
import 'package:travel_connect/core/design_system/tokens/app_dimens.dart';
import 'package:travel_connect/core/design_system/tokens/app_typography.dart';

void main() {
  testWidgets('6 kiểu chữ token ở 130% trong khung 360×640 không tràn',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const sample = 'Chuyến đi Đà Lạt – Nha Trang: lịch trình ước tính';
    Widget build(double scale) => MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(360, 640),
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSize.layoutGutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final style in [
                    AppTypography.titleLg,
                    AppTypography.titleMd,
                    AppTypography.body,
                    AppTypography.bodySm,
                    AppTypography.label,
                    AppTypography.money,
                  ])
                    Row(
                      children: [
                        Expanded(child: Text(sample, style: style)),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      );

    List<Size> sizes() => [
          for (var i = 0; i < 6; i++) tester.getSize(find.text(sample).at(i)),
        ];

    await tester.pumpWidget(build(1.0));
    final normal = sizes();
    await tester.pumpWidget(build(1.3));
    await tester.pumpAndSettle();
    final scaled = sizes();

    for (var i = 0; i < 6; i++) {
      // 130% phải thật sự được áp dụng, và chữ vẫn nằm trong lề 360 − 2×16.
      expect(scaled[i].height, greaterThan(normal[i].height), reason: 'kiểu $i');
      expect(scaled[i].width, lessThanOrEqualTo(360 - 2 * AppSize.layoutGutter),
          reason: 'kiểu $i');
    }
    expect(tester.takeException(), isNull);
    expect(find.text(sample), findsNWidgets(6));
  });
}
