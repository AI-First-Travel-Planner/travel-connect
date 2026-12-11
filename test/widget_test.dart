import 'package:flutter_test/flutter_test.dart';
import 'package:travel_connect/main.dart';

void main() {
  testWidgets('Ứng dụng khởi động được', (tester) async {
    await tester.pumpWidget(const TravelConnectApp());
    await tester.pump();

    expect(find.byType(TravelConnectApp), findsOneWidget);
  });
}
