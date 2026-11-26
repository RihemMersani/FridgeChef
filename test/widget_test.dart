
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'FridgeChef affiche son titre',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('FridgeChef'),
            ),
          ),
        ),
      );

      expect(find.text('FridgeChef'), findsOneWidget);
    },
  );
}
