import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../sheets/new_order_sheet.dart';
import '../widgets/floating_cart_bar.dart';
import '../widgets/floating_pill_nav_bar.dart';
import '../widgets/header_bar.dart';
import 'menu_tab_view.dart';
import 'order_history_view.dart';
import 'orders_tab_view.dart';
import 'shift_summary_view.dart';
import 'staff_settings_view.dart';

class StaffDashboardView extends StatelessWidget {
  final KarinderyaController controller;

  const StaffDashboardView({super.key, required this.controller});

  void _openNewOrderSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => NewOrderSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKitchen = controller.kitchenMode;
    final currentIndex = controller.staffTabIndex.clamp(0, 4);
    final activeOrdersCount = controller.getOrderCountByStatus(OrderStatus.preparing) +
        controller.getOrderCountByStatus(OrderStatus.ready);

    return Scaffold(
      extendBody: true,
      backgroundColor: isKitchen ? AppColors.kitchenBg : AppColors.warmCream,
      floatingActionButton: currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _openNewOrderSheet(context),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.add_shopping_cart, size: 20),
              label: Text(
                'Bagong Order',
                style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header Bar with Live Philippine Standard Time (PST) Clock
            HeaderBar(controller: controller),

            // Tab Body with Stack for Floating Cart Bar
            Expanded(
              child: Stack(
                children: [
                  // Tab Screens
                  IndexedStack(
                    index: currentIndex,
                    children: [
                      MenuTabView(controller: controller),
                      OrdersTabView(controller: controller),
                      OrderHistoryView(controller: controller),
                      ShiftSummaryView(controller: controller),
                      StaffSettingsView(controller: controller),
                    ],
                  ),

                  // Floating Cart Bar (Above Floating Nav)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 86,
                    child: FloatingCartBar(controller: controller),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Truly Floating Pill-Shaped Bottom Navigation Bar
      bottomNavigationBar: FloatingPillNavBar(
        currentIndex: currentIndex,
        isKitchen: isKitchen,
        onTap: controller.setStaffTabIndex,
        items: [
          const FloatingNavItemData(icon: Icons.restaurant, label: 'Menu'),
          FloatingNavItemData(
            icon: Icons.receipt_long_outlined,
            label: 'Orders',
            badgeCount: activeOrdersCount > 0 ? activeOrdersCount : null,
          ),
          const FloatingNavItemData(icon: Icons.history_rounded, label: 'History'),
          const FloatingNavItemData(icon: Icons.account_balance_wallet_outlined, label: 'Shift'),
          const FloatingNavItemData(icon: Icons.settings_outlined, label: 'Settings'),
        ],
      ),
    );
  }
}
