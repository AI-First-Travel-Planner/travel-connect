// BUG-065: đệm đáy của tấm trượt phải theo bàn phím trong lúc tấm đang mở.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/core/widgets/app_widgets.dart';

void main() {
  testWidgets('bàn phím hạ sau khi tấm đã mở thì không để lại khoảng trống, mở lại thì tấm lên theo', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showAppSheet<void>(
              context: context,
              child: const SizedBox(key: Key('body'), height: 100, width: double.infinity),
            ),
            child: const Text('mở'),
          ),
        ),
      ),
    );
    double bottom() => tester.getBottomLeft(find.byKey(const Key('body'))).dy;

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
    expect(bottom(), 500);

    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    expect(bottom(), 800);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(bottom(), 500);
  });
}
