import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karinderya_mobile_application/controllers/karinderya_controller.dart';
import 'package:karinderya_mobile_application/models/app_state.dart';
import 'package:karinderya_mobile_application/views/splash/splash_view.dart';
import 'package:karinderya_mobile_application/views/widgets/salakot_mascot_widget.dart';

void main() {
  group('Welcome / Splash View Redesign Tests', () {
    late KarinderyaController controller;

    setUp(() {
      controller = KarinderyaController();
    });

    testWidgets('Renders Salakot Mascot, Brand Title, Subtitle, and Buttons', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SplashView(controller: controller),
        ),
      );
      await tester.pump();

      // 1. Verify Salakot Mascot Widget is rendered
      expect(find.byType(SalakotMascotWidget), findsOneWidget);
      expect(find.text('Karinderiya'), findsOneWidget);

      // 2. Verify Subtitle
      expect(find.text('Orders, payments, and daily sales in one place.'), findsOneWidget);

      // 3. Verify Action Buttons
      expect(find.widgetWithText(ElevatedButton, 'Sign in'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Create an account'), findsOneWidget);
    });

    testWidgets('Tapping "Sign in" navigates to Login Screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SplashView(controller: controller),
        ),
      );
      await tester.pump();

      expect(controller.screen, ScreenState.splash);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(controller.screen, ScreenState.login);
    });

    testWidgets('Tapping "Create an account" opens modal bottom sheet', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SplashView(controller: controller),
        ),
      );
      await tester.pump();

      await tester.tap(find.widgetWithText(OutlinedButton, 'Create an account'));
      await tester.pumpAndSettle();

      expect(find.text('Need an Account?'), findsOneWidget);
      expect(find.text('Understood'), findsOneWidget);

      // Close modal
      await tester.tap(find.text('Understood'));
      await tester.pumpAndSettle();

      expect(find.text('Need an Account?'), findsNothing);
    });
  });
}
