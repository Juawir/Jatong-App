import 'package:flutter_test/flutter_test.dart';
import 'package:jawir/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MomentumBlueApp());
    await tester.pumpAndSettle();

    // Verify Dashboard loads (it's the default tab)
    expect(find.text('Hello, Andi 👋'), findsOneWidget);
  });
}
