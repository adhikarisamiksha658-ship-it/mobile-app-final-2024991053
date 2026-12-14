import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_final_2024991053/main.dart';

void main() {
  testWidgets('Sajilo Recipes app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const SajiloRecipesApp());

    expect(find.byType(SajiloRecipesApp), findsOneWidget);
  });
}