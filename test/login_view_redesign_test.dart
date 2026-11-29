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
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign in to open your store.'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
      expect(find.byIcon(Icons.wb_sunny_outlined), findsOneWidget);

      // 2. Verify Email or phone and Password field labels
      expect(find.text('Email or phone'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);

      // 3. Verify "Forgot password?" link
      expect(find.text('Forgot password?'), findsOneWidget);

      // 4. Verify "Sign in" primary button
      expect(find.widgetWithText(ElevatedButton, 'Sign in'), findsOneWidget);

      // 5. Verify "New to Karinderiya? Create an account" link
      expect(find.textContaining('New to Karinderiya?'), findsOneWidget);
      expect(find.textContaining('Create an account'), findsOneWidget);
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

    testWidgets('Create an account opens modal bottom sheet', (WidgetTester tester) async {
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

      final createAccountFinder = find.textContaining('Create an account');
      await tester.ensureVisible(createAccountFinder);
      await tester.tap(createAccountFinder);
      await tester.pumpAndSettle();

      expect(find.text('Need an Account?'), findsOneWidget);
      expect(find.text('Understood'), findsOneWidget);

      await tester.tap(find.text('Understood'));
      await tester.pumpAndSettle();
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
