import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karinderya_mobile_application/controllers/karinderya_controller.dart';
import 'package:karinderya_mobile_application/models/app_state.dart';
import 'package:karinderya_mobile_application/views/auth/login_view.dart';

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

      // 1. Verify Header branding and subtitle
      expect(find.text('Karinderiya'), findsOneWidget);
      expect(find.text('Point of sale and order management'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
      expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);

      // 2. Verify "Sign in" heading and description
      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('Use your staff or owner account.'), findsOneWidget);

      // 3. Verify Email and Password field labels and inputs
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.byIcon(Icons.mail_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);

      // 4. Verify "Remember me" checkbox and "Forgot password?" link
      expect(find.text('Remember me'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);

      // 5. Verify "Sign in →" primary button
      expect(find.widgetWithText(ElevatedButton, 'Sign in'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);

      // 6. Verify "New shop? Create an account" link is removed as requested
      expect(find.textContaining('New shop?'), findsNothing);
      expect(find.textContaining('Create an account'), findsNothing);

      // 7. Verify Terms of Use and Privacy Policy links
      expect(find.text('Terms of Use'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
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

      // Tap "Sign in"
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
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

      // Initial state has visibility outline icon
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      // Tap visibility toggle
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();

      // State is now revealed with visibility_off icon
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      // Tap again to hide
      await tester.tap(find.byTooltip('Hide password'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    });

    testWidgets('Remember me checkbox toggles checked state', (WidgetTester tester) async {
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

      // Initially checked
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Tap "Remember me"
      await tester.tap(find.text('Remember me'));
      await tester.pumpAndSettle();

      // Now unchecked
      expect(find.byIcon(Icons.check_rounded), findsNothing);

      // Tap again to re-check
      await tester.tap(find.text('Remember me'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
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

      final forgotPassFinder = find.text('Forgot password?');
      await tester.ensureVisible(forgotPassFinder);
      await tester.tap(forgotPassFinder);
      await tester.pumpAndSettle();

      expect(find.textContaining('Aling Nena'), findsWidgets);
      expect(find.text('Got it'), findsOneWidget);

      // Dismiss
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
    });

    testWidgets('Dark mode button toggles dark mode styling on login page', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();
      expect(controller.kitchenMode, isFalse);

      await tester.pumpWidget(
        MaterialApp(
          home: LoginView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Light mode shows sun outlined icon
      expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);

      // Tap dark mode toggle
      await tester.tap(find.byIcon(Icons.wb_sunny_outlined));
      await tester.pumpAndSettle();

      // Dark mode active
      expect(controller.kitchenMode, isTrue);
      expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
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

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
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
