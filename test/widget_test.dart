import 'package:flutter_test/flutter_test.dart';
import 'package:sumobot_controller/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SumobotApp());
    expect(find.byType(SumobotApp), findsOneWidget);
  });
}
