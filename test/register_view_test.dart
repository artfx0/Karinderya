import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karinderya_mobile_application/controllers/karinderya_controller.dart';
import 'package:karinderya_mobile_application/models/app_state.dart';
import 'package:karinderya_mobile_application/services/smtp_service.dart';
import 'package:karinderya_mobile_application/views/auth/register_view.dart';
import 'package:karinderya_mobile_application/views/owner/staff_tab_view.dart';
import 'package:karinderya_mobile_application/views/splash/splash_view.dart';

void main() {
  group('Register View & Staff Approval Tests', () {
    testWidgets('Renders all required fields, removes Store name, and matches reference layout',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: RegisterView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Header elements
      expect(find.text('Create your account'), findsOneWidget);
      expect(find.text('Set up your store in a minute.'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);

      // 2. First name and Last name (separated)
      expect(find.text('First name'), findsOneWidget);
      expect(find.text('Last name'), findsOneWidget);
      expect(find.text('Juan'), findsOneWidget); // Hint
      expect(find.text('Dela Cruz'), findsOneWidget); // Hint

      // 3. Gender field
      expect(find.text('Gender'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);

      // 4. Email or phone
      expect(find.text('Email or phone'), findsOneWidget);
      expect(find.text('name@store.com'), findsOneWidget);

      // 5. Password
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('At least 8 characters'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      // 6. Verification: "Store name" is explicitly REMOVED
      expect(find.text('Store name'), findsNothing);
      expect(find.text('Your karinderya name'), findsNothing);

      // 7. Action Button
      expect(find.widgetWithText(ElevatedButton, 'Create account'), findsOneWidget);

      // 8. Bottom Footer
      expect(find.textContaining('Already have an account?'), findsOneWidget);
      expect(find.textContaining('Sign in'), findsOneWidget);
    });

    testWidgets('Tapping Create an account on SplashView navigates to Register screen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: SplashView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      final createAccountBtn = find.widgetWithText(OutlinedButton, 'Create an account');
      expect(createAccountBtn, findsOneWidget);

      await tester.tap(createAccountBtn);
      await tester.pumpAndSettle();

      expect(controller.screen, ScreenState.register);
    });

    testWidgets('Validation triggers when fields are empty or password is short',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();

      await tester.pumpWidget(
        MaterialApp(
          home: RegisterView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Submit empty form
      final submitBtn = find.widgetWithText(ElevatedButton, 'Create account');
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Please enter your first name.'), findsOneWidget);
      expect(find.text('Please enter your last name.'), findsOneWidget);
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      expect(find.text('Password must be at least 8 characters.'), findsOneWidget);
    });

    testWidgets('Submitting valid form dispatches SMTP notification and opens success modal with Gmail redirect',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();
      final initialSentCount = SmtpService.instance.sentLog.length;

      await tester.pumpWidget(
        MaterialApp(
          home: RegisterView(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Enter First Name
      final textFields = find.byType(TextField);
      await tester.enterText(textFields.at(0), 'Rosa');
      // Enter Last Name
      await tester.enterText(textFields.at(1), 'Magtanggol');
      // Enter Email
      await tester.enterText(textFields.at(2), 'rosa.staff@karinderya.ph');
      // Enter Password (>= 8 chars)
      await tester.enterText(textFields.at(3), 'supersecret123');
      await tester.pump();

      // Submit
      final submitBtn = find.widgetWithText(ElevatedButton, 'Create account');
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Verify SMTP transmission was recorded
      expect(SmtpService.instance.sentLog.length, initialSentCount + 1);
      final lastEmail = SmtpService.instance.sentLog.first;
      expect(lastEmail.to, 'alingnena@karinderya.ph');
      expect(lastEmail.subject, contains('Rosa Magtanggol'));
      expect(lastEmail.statusCode, 250);

      // Verify pending registration created in controller
      expect(
        controller.pendingRegistrations.any((r) => r.email == 'rosa.staff@karinderya.ph'),
        isTrue,
      );

      // Verify Success Modal UI
      expect(find.text('Approval Request Dispatched!'), findsOneWidget);
      expect(find.textContaining('Rosa Magtanggol'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Open Gmail Inbox'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Go to Sign in'), findsOneWidget);

      // Tap "Go to Sign in"
      await tester.tap(find.widgetWithText(OutlinedButton, 'Go to Sign in'));
      await tester.pumpAndSettle();

      expect(controller.screen, ScreenState.login);
    });

    testWidgets('Owner approval flow: Unapproved account cannot log in; approved account logs in successfully',
        (WidgetTester tester) async {
      final controller = KarinderyaController();

      // Register candidate
      final regResult = await controller.registerStaff(
        firstName: 'Benny',
        lastName: 'Santos',
        gender: 'Male',
        email: 'benny.santos@karinderya.ph',
        password: 'password1234',
      );
      expect(regResult.success, isTrue);

      final candidate = controller.pendingRegistrations.firstWhere(
        (r) => r.email == 'benny.santos@karinderya.ph',
      );
      expect(candidate.isApproved, isFalse);

      // Attempt login while unapproved -> MUST FAIL
      final loginBeforeApproval = controller.loginWithCredentials(
        'benny.santos@karinderya.ph',
        'password1234',
      );
      expect(loginBeforeApproval, isFalse);
      expect(
        controller.lastLoginError,
        contains('pending approval from store owner Aling Nena'),
      );

      // Owner approves candidate
      final approvalResult = await controller.approveStaffRegistration(candidate.id);
      expect(approvalResult.success, isTrue);
      expect(
        controller.pendingRegistrations.any((r) => r.id == candidate.id),
        isFalse,
      );

      // Verify SMTP confirmation email was sent to staff email
      final lastEmail = SmtpService.instance.sentLog.first;
      expect(lastEmail.to, 'benny.santos@karinderya.ph');
      expect(lastEmail.subject, contains('CONFIRMED & ACCEPTED'));
      expect(lastEmail.body, contains('Benny'));

      // Attempt login after approval -> MUST SUCCEED
      final loginAfterApproval = controller.loginWithCredentials(
        'benny.santos@karinderya.ph',
        'password1234',
      );
      expect(loginAfterApproval, isTrue);
      expect(controller.screen, ScreenState.staff);
      expect(controller.currentStaffName, 'Benny Santos');
    });

    testWidgets('Owner Staff Tab UI: Shows pending candidate, clicking Confirm triggers SMTP notification and enrolls staff',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final controller = KarinderyaController();
      controller.loginWithCredentials('owner@karinderya.ph', 'owner123');
      controller.setOwnerTabIndex(2); // Staff tab

      // Register candidate first
      await controller.registerStaff(
        firstName: 'Elena',
        lastName: 'Cortez',
        gender: 'Female',
        email: 'elena.cortez@karinderya.ph',
        password: 'password1234',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => StaffTabView(controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify pending candidate is rendered
      expect(find.text('Pending Staff Approvals'), findsOneWidget);
      expect(find.text('Elena Cortez'), findsOneWidget);
      expect(find.textContaining('elena.cortez@karinderya.ph'), findsOneWidget);

      final confirmBtn = find.widgetWithText(ElevatedButton, 'Confirm');
      expect(confirmBtn, findsOneWidget);

      final initialSentCount = SmtpService.instance.sentLog.length;

      // Tap Confirm in the Owner Staff Page
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // Verify SMTP approval email sent to Elena's email
      expect(SmtpService.instance.sentLog.length, initialSentCount + 1);
      final approvalEmail = SmtpService.instance.sentLog.first;
      expect(approvalEmail.to, 'elena.cortez@karinderya.ph');
      expect(approvalEmail.subject, contains('CONFIRMED & ACCEPTED'));

      // Candidate is no longer pending
      expect(find.text('Elena Cortez'), findsOneWidget); // Now in active staff list!
      expect(find.text('Staff Registrations'), findsOneWidget); // Switched to 0 pending state
      expect(find.text('Open Gmail'), findsOneWidget); // SnackBar action present
    });
  });
}
