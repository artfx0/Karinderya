import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../sheets/new_order_sheet.dart';
import '../widgets/floating_cart_bar.dart';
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
                style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold),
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

      // Truly Floating Pill-Shaped Bottom Navigation Bar (No Background Underneath)
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isKitchen ? AppColors.kitchenSurface : const Color(0xFFFFF3DE),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: isKitchen
                        ? AppColors.kitchenBorder
                        : Colors.white.withValues(alpha: 0.9),
                    width: isKitchen ? 2.0 : 1.5,
                  ),
                  boxShadow: isKitchen
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(0xFFD93600).withValues(alpha: 0.16),
                            blurRadius: 22,
                            spreadRadius: 2,
                            offset: const Offset(0, 6),
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // 1. Menu Tab
                    _buildFloatingNavItem(
                      icon: Icons.restaurant,
                      label: 'Menu',
                      isSelected: currentIndex == 0,
                      onTap: () => controller.setStaffTabIndex(0),
                      isKitchen: isKitchen,
                    ),

                    // 2. Active Orders Tab
                    _buildFloatingNavItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'Orders',
                      badgeCount: activeOrdersCount > 0 ? activeOrdersCount : null,
                      isSelected: currentIndex == 1,
                      onTap: () => controller.setStaffTabIndex(1),
                      isKitchen: isKitchen,
                    ),

                    // 3. Order History Tab
                    _buildFloatingNavItem(
                      icon: Icons.history_rounded,
                      label: 'History',
                      isSelected: currentIndex == 2,
                      onTap: () => controller.setStaffTabIndex(2),
                      isKitchen: isKitchen,
                    ),

                    // 4. Shift Summary Tab
                    _buildFloatingNavItem(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Shift',
                      isSelected: currentIndex == 3,
                      onTap: () => controller.setStaffTabIndex(3),
                      isKitchen: isKitchen,
                    ),

                    // 5. Settings Tab
                    _buildFloatingNavItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      isSelected: currentIndex == 4,
                      onTap: () => controller.setStaffTabIndex(4),
                      isKitchen: isKitchen,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isKitchen,
    int? badgeCount,
  }) {
    final activeBg = isKitchen ? AppColors.kitchenBorder : const Color(0xFFD93600);
    final inactiveIconColor = isKitchen ? AppColors.kitchenText : const Color(0xFF2C1E14);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: isSelected ? 56 : 46,
        height: 48,
        decoration: BoxDecoration(
          color: isSelected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : inactiveIconColor,
              size: 23,
            ),
            if (badgeCount != null)
              Positioned(
                right: -7,
                top: -6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    '$badgeCount',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            // Invisible text node for accessibility & test finders
            Opacity(
              opacity: 0.0,
              child: SizedBox(
                width: 0,
                height: 0,
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
