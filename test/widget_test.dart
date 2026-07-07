import 'package:flutter_test/flutter_test.dart';
import 'package:macro_target/main.dart';

void main() {
  testWidgets('MacroTarget prototype renders core controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MacroTargetPrototypeApp());

    expect(find.text('P'), findsOneWidget);
    expect(find.text('F'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
  });
}
