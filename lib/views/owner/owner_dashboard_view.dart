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
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: controller.kitchenMode ? AppColors.kitchenText : AppColors.darkBrown,
          ),
        ),
        content: Text(
          'Babalik sa login screen ng Karinderya POS.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: controller.kitchenMode ? const Color(0xFFA8A29E) : AppColors.mutedBrown,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              'Kanselahin',
              style: GoogleFonts.plusJakartaSans(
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
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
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
                color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFF1EDE8),
                    width: 1.0,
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
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFFC03200),
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E1A17),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'OWNER',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Aling Nena's · ${_getTimeGreeting()}",
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Actions: Circular Sun Button & Logout Button with shadows
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isKitchen ? const Color(0xFF262628) : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isKitchen ? const Color(0xFF38383C) : const Color(0xFFE8DFD5),
                            width: 1.0,
                          ),
                          boxShadow: isKitchen
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            isKitchen ? Icons.dark_mode_rounded : Icons.wb_sunny_outlined,
                            color: isKitchen ? AppColors.kitchenText : const Color(0xFF4A403A),
                            size: 19,
                          ),
                          onPressed: () => controller.toggleKitchenMode(),
                          tooltip: 'Theme',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: isKitchen ? const Color(0xFF262628) : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isKitchen ? const Color(0xFF38383C) : const Color(0xFFE8DFD5),
                            width: 1.0,
                          ),
                          boxShadow: isKitchen
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.logout, color: Color(0xFFC03200), size: 19),
                          onPressed: () => _showLogoutConfirmDialog(context),
                          tooltip: 'Mag-log out',
                        ),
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

      // Floating Pill-Shaped Bottom Navigation Bar with Shadow
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFEDE4DA),
                    width: 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // 1. Dashboard Tab
                    Expanded(
                      child: _buildFloatingNavItem(
                        icon: Icons.bar_chart_rounded,
                        label: 'Dashboard',
                        isSelected: currentIndex == 0,
                        onTap: () => controller.setOwnerTabIndex(0),
                        isKitchen: isKitchen,
                      ),
                    ),

                    // 2. Menu Tab
                    Expanded(
                      child: _buildFloatingNavItem(
                        icon: Icons.restaurant_rounded,
                        label: 'Menu',
                        isSelected: currentIndex == 1,
                        onTap: () => controller.setOwnerTabIndex(1),
                        isKitchen: isKitchen,
                      ),
                    ),

                    // 3. Staff Tab
                    Expanded(
                      child: _buildFloatingNavItem(
                        icon: Icons.badge_outlined,
                        label: 'Staff',
                        isSelected: currentIndex == 2,
                        onTap: () => controller.setOwnerTabIndex(2),
                        isKitchen: isKitchen,
                      ),
                    ),

                    // 4. Utang Tab
                    Expanded(
                      child: _buildFloatingNavItem(
                        icon: Icons.menu_book_rounded,
                        label: 'Utang',
                        isSelected: currentIndex == 3,
                        onTap: () => controller.setOwnerTabIndex(3),
                        isKitchen: isKitchen,
                      ),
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
  }) {
    final activeTextColor = const Color(0xFFC03200);
    final inactiveTextColor = isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? (isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFFFF0E8))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? activeTextColor : inactiveTextColor,
                size: 21,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? activeTextColor : inactiveTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
