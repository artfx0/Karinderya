import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karinderya_mobile_application/controllers/karinderya_controller.dart';
import 'package:karinderya_mobile_application/models/app_state.dart';
import 'package:karinderya_mobile_application/views/auth/login_view.dart';
import 'package:karinderya_mobile_application/views/widgets/social_login_buttons.dart';

void main() {
  group('Login View Redesign Tests', () {
    testWidgets('Renders all reference design elements faithfully', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: LoginView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Verify "Sign In" heading
      expect(find.text('Sign In'), findsOneWidget);

      // 2. Verify Email and Password fields
      expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);

      // 3. Verify Suffix Icons (mail and lock)
      expect(find.byIcon(Icons.mail_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

      // 4. Verify "Forgot your Password?" link
      expect(find.text('Forgot your Password?'), findsOneWidget);

      // 5. Verify "Continue" primary button
      expect(find.widgetWithText(ElevatedButton, 'Continue'), findsOneWidget);

      // 6. Verify Terms of Use and Privacy Policy links
      expect(find.text('Terms of Use'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);

      // 7. Verify Social login row (Facebook, Google, Apple)
      expect(find.byType(SocialLoginRow), findsOneWidget);
      expect(find.text('f'), findsOneWidget);
      expect(find.text('G'), findsOneWidget);

      // 8. Verify "Sign Up!" footer link
      expect(find.text('Sign Up!'), findsOneWidget);
    });

    testWidgets('Validation triggers when email or password is empty or invalid', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: LoginView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Clear both fields
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), '');
      await tester.enterText(textFields.at(1), '');
      await tester.pump();

      // Tap "Continue"
      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
      await tester.pumpAndSettle();

      // Verify validation error messages
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      expect(find.text('Please enter your password.'), findsOneWidget);
    });

    testWidgets('Password visibility toggle toggles obscured state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: LoginView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Initial state has lock outline
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

      // Tap visibility toggle
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();

      // State is now revealed with lock open
      expect(find.byIcon(Icons.lock_open_rounded), findsOneWidget);

      // Tap again to hide
      await tester.tap(find.byTooltip('Hide password'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    });

    testWidgets('Forgot password opens modal bottom sheet', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: LoginView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      final forgotPassFinder = find.text('Forgot your Password?');
      await tester.ensureVisible(forgotPassFinder);
      await tester.tap(forgotPassFinder);
      await tester.pumpAndSettle();

      expect(find.textContaining('Aling Nena'), findsWidgets);
      expect(find.text('Got it'), findsOneWidget);

      // Dismiss
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
    });

    testWidgets('Social login opens demo quick-fill sheet', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: LoginView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Google button
      await tester.tap(find.text('G'));
      await tester.pumpAndSettle();

      expect(find.text('Sign In with Google'), findsOneWidget);
      expect(find.text('Staff Demo'), findsOneWidget);
      expect(find.text('Owner Demo'), findsOneWidget);

      // Tap Owner Demo
      await tester.tap(find.text('Owner Demo'));
      await tester.pumpAndSettle();

      // Modal closed
      expect(find.text('Sign In with Google'), findsNothing);
    });

    testWidgets('Valid credentials login transitions screen state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: LoginView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Fill valid staff credentials
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'staff@karinderya.ph');
      await tester.enterText(textFields.at(1), 'staff');
      await tester.pump();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
      await tester.pumpAndSettle();

      // Controller should now be in staff screen state
      expect(controller.screen, ScreenState.staff);
      expect(controller.role, UserRole.staff);
    });

    testWidgets('Small screen responsiveness has no overflow', (WidgetTester tester) async {
      // Test constrained compact screen (320 x 568 px)
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: LoginView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll down to verify smooth scrolling without overflow exceptions
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
