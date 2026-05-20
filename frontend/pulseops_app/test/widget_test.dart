import 'package:flutter_test/flutter_test.dart';
import 'package:pulseops_app/main.dart';

void main() {
  testWidgets('App loads splash then shell', (WidgetTester tester) async {
    await tester.pumpWidget(const PulseOpsApp());
    expect(find.text('PulseOps AI'), findsWidgets);
  });
}
