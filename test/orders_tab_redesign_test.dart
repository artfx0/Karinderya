import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karinderya_mobile_application/controllers/karinderya_controller.dart';
import 'package:karinderya_mobile_application/views/staff/orders_tab_view.dart';

void main() {
  testWidgets('OrdersTabView Redesign Tests: renders according to reference image with smaller text and English copy',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final controller = KarinderyaController();
    controller.loginWithCredentials('staff@karinderya.ph', 'staff123');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimatedBuilder(
            animation: controller,
            builder: (context, _) => OrdersTabView(controller: controller),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Verify Header section
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);

    // 2. Verify Segmented tabs
    expect(find.text('Preparing'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Served'), findsOneWidget);

    // 3. Verify Order #1040 Table badge & Payment status badge
    expect(find.text('Order #1040'), findsOneWidget);
    expect(find.text('Table 02'), findsOneWidget);
    expect(find.text('Paid'), findsWidgets);

    // 4. Verify Dishes & Quantity as plain text (no corner/background box on x1)
    expect(find.textContaining('Adobo'), findsWidgets);
    expect(find.text('x1'), findsWidgets);

    // 5. Verify English Total string (NOT "piraso")
    expect(find.text('Total · 2 items'), findsOneWidget);
    expect(find.text('₱ 110'), findsOneWidget);

    // 6. Verify Action button
    expect(find.text('Mark Ready'), findsOneWidget);

    // 7. Verify Footer note
    expect(find.text("That's everything for now. New orders will show up here."), findsOneWidget);

    // 8. Tap Mark Ready to test status progression
    await tester.tap(find.text('Mark Ready').first);
    await tester.pumpAndSettle();

    // Switch to Ready tab
    await tester.tap(find.text('Ready'));
    await tester.pumpAndSettle();

    expect(find.text('Mark Served'), findsWidgets);
  });
}
