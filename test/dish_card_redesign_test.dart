import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karinderya_mobile_application/controllers/karinderya_controller.dart';
import 'package:karinderya_mobile_application/views/widgets/dish_card.dart';

void main() {
  group('DishCard Redesign Tests', () {
    late KarinderyaController controller;

    setUp(() {
      controller = KarinderyaController();
      controller.loginWithCredentials('staff@karinderya.ph', 'staff123');
    });

    testWidgets('Renders dish details, stock indicator, price, and add button', (WidgetTester tester) async {
      final dish = controller.dishes.first; // Chicken Adobo (12/15 left, 80%, P90)

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 180,
              height: 280,
              child: DishCard(
                dish: dish,
                controller: controller,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // 1. Verify Dish Name and Price
      expect(find.text(dish.name), findsOneWidget);
      expect(find.text('₱${dish.price.toStringAsFixed(0)}'), findsOneWidget);

      // 2. Verify Stock Ratio & Percentage
      expect(find.text('${dish.stock} / ${dish.cap} left'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);

      // 3. Verify Progress Bar and Add Icon
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
    });

    testWidgets('Tapping "+" adds to cart and displays quantity badge', (WidgetTester tester) async {
      final dish = controller.dishes.first;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 180,
              height: 280,
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) => DishCard(
                  dish: dish,
                  controller: controller,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Before tapping, no badge
      expect(find.text('1×'), findsNothing);

      // Tap + button
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      // In cart, badge appears
      expect(find.text('1×'), findsOneWidget);
      expect(controller.cart.any((item) => item.dish.id == dish.id), isTrue);

      // Tap + button again
      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();

      expect(find.text('2×'), findsOneWidget);
    });

    testWidgets('Tapping "•••" opens action sheet', (WidgetTester tester) async {
      final dish = controller.dishes.first;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 180,
              height: 280,
              child: DishCard(
                dish: dish,
                controller: controller,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pumpAndSettle();

      expect(find.text('I-marka bilang Sold Out'), findsOneWidget);

      // Tap toggle
      await tester.tap(find.text('I-marka bilang Sold Out'));
      await tester.pumpAndSettle();

      expect(controller.dishes.firstWhere((d) => d.id == dish.id).isSoldOut, isTrue);
    });
  });
}
