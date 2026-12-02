import 'package:flutter_test/flutter_test.dart';
import 'package:simple_calculator/main.dart';

void main() {
  testWidgets('addition works', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('8'));
    await tester.tap(find.text('='));
    await tester.pump();

    expect(find.text('15'), findsOneWidget);
  });

  testWidgets('division by zero shows error', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('5'));
    await tester.tap(find.text('÷'));
    await tester.tap(find.text('0'));
    await tester.tap(find.text('='));
    await tester.pump();

    expect(find.text('Error'), findsOneWidget);
  });
}
