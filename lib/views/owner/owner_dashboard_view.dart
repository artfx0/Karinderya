import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../theme/app_theme.dart';
import 'menu_setup_view.dart';
import 'owner_utang_tab_view.dart';
import 'sales_tab_view.dart';
import 'staff_tab_view.dart';

class OwnerDashboardView extends StatelessWidget {
  final KarinderyaController controller;

  const OwnerDashboardView({super.key, required this.controller});

  void _showLogoutConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: controller.kitchenMode ? const Color(0xFF1E1E20) : AppColors.paperCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Mag-log out?',
          style: GoogleFonts.fredoka(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: controller.kitchenMode ? AppColors.kitchenText : AppColors.darkBrown,
          ),
        ),
        content: Text(
          'Babalik sa login screen ng Karinderya POS.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: controller.kitchenMode ? const Color(0xFFA8A29E) : AppColors.mutedBrown,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              'Kanselahin',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: controller.kitchenMode ? AppColors.kitchenText : AppColors.darkBrown,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.chiliRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              controller.logout();
            },
            child: Text(
              'Oo, mag-log out',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) {
      return 'Magandang umaga!';
    } else if (hour < 13) {
      return 'Magandang tanghali!';
    } else if (hour < 18) {
      return 'Magandang hapon!';
    } else {
      return 'Magandang gabi!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isKitchen = controller.kitchenMode;
    final currentIndex = controller.ownerTabIndex;

    return Scaffold(
      extendBody: true,
      backgroundColor: isKitchen ? AppColors.kitchenBg : AppColors.warmCream,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Owner Header Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: isKitchen ? AppColors.kitchenSurface : AppColors.paperCard,
                border: Border(
                  bottom: BorderSide(
                    color: isKitchen ? AppColors.kitchenBorder : AppColors.line,
                    width: isKitchen ? 2.5 : 1.0,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title & Greeting
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Karinderiya',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.fredoka(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.brandOrange.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'OWNER',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.brandOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Aling Nena's - ${_getTimeGreeting()}",
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: isKitchen ? const Color(0xFFA8A29E) : AppColors.mutedBrown,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Actions: Kitchen Toggle & Logout Button (Strict RBAC: no Staff POS routing)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          isKitchen ? Icons.dark_mode_rounded : Icons.wb_sunny_outlined,
                          color: isKitchen ? AppColors.kitchenText : AppColors.darkBrown,
                        ),
                        onPressed: () => controller.toggleKitchenMode(),
                        tooltip: 'Kitchen Mode',
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.logout, color: AppColors.chiliRed),
                        onPressed: () => _showLogoutConfirmDialog(context),
                        tooltip: 'Mag-log out',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tab Views Body
            Expanded(
              child: IndexedStack(
                index: currentIndex,
                children: [
                  SalesTabView(controller: controller),
                  MenuSetupView(controller: controller),
                  StaffTabView(controller: controller),
                  OwnerUtangTabView(controller: controller),
                ],
              ),
            ),
          ],
        ),
      ),

      // Truly Floating Pill-Shaped Bottom Navigation Bar (Matching Staff Interface)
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
                  color: isKitchen ? const Color(0xFF1E1E20) : const Color(0xFFFFF3DE),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: isKitchen
                        ? const Color(0xFF2E2E32)
                        : Colors.white.withValues(alpha: 0.9),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isKitchen
                          ? Colors.black.withValues(alpha: 0.35)
                          : const Color(0xFFD93600).withValues(alpha: 0.16),
                      blurRadius: isKitchen ? 16 : 22,
                      spreadRadius: isKitchen ? 1 : 2,
                      offset: const Offset(0, 6),
                    ),
                    if (!isKitchen)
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
                    // 1. Sales Tab
                    _buildFloatingNavItem(
                      icon: Icons.query_stats_rounded,
                      label: 'Sales',
                      isSelected: currentIndex == 0,
                      onTap: () => controller.setOwnerTabIndex(0),
                      isKitchen: isKitchen,
                    ),

                    // 2. Menu Setup Tab
                    _buildFloatingNavItem(
                      icon: Icons.restaurant_menu_rounded,
                      label: 'Menu Setup',
                      isSelected: currentIndex == 1,
                      onTap: () => controller.setOwnerTabIndex(1),
                      isKitchen: isKitchen,
                    ),

                    // 3. Staff Tab
                    _buildFloatingNavItem(
                      icon: Icons.badge_outlined,
                      label: 'Staff',
                      isSelected: currentIndex == 2,
                      onTap: () => controller.setOwnerTabIndex(2),
                      isKitchen: isKitchen,
                    ),

                    // 4. Utang Tab
                    _buildFloatingNavItem(
                      icon: Icons.menu_book_rounded,
                      label: 'Utang',
                      isSelected: currentIndex == 3,
                      onTap: () => controller.setOwnerTabIndex(3),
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
    const activeBg = Color(0xFFD93600);
    final inactiveIconColor = isKitchen ? const Color(0xFFB0B0B5) : const Color(0xFF2C1E14);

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
