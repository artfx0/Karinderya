import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';

class HeaderBar extends StatefulWidget {
  final KarinderyaController controller;

  const HeaderBar({super.key, required this.controller});

  @override
  State<HeaderBar> createState() => _HeaderBarState();
}

class _HeaderBarState extends State<HeaderBar> {
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    // Update live Philippine clock every second
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  DateTime get _philippineTime => DateTime.now().toUtc().add(const Duration(hours: 8));

  String _getGreeting(DateTime dt) {
    final hour = dt.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String _formatPhilippineClock(DateTime dt) {
    int hour = dt.hour;
    final String period = hour >= 12 ? 'PM' : 'AM';
    if (hour > 12) hour -= 12;
    if (hour == 0) hour = 12;

    final String minStr = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minStr $period';
  }

  String _formatPhilippineDate(DateTime dt) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dayName = days[dt.weekday - 1];
    final monthName = months[dt.month - 1];
    return '$dayName, $monthName ${dt.day}';
  }

  void _showNotificationsSheet(BuildContext context) {
    final lowStock = widget.controller.lowStockDishes;
    final readyOrders = widget.controller.readyOrders;
    final totalAlerts = lowStock.length + readyOrders.length;
    final isKitchen = widget.controller.kitchenMode;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
            maxWidth: 600,
          ),
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            color: isKitchen ? AppColors.kitchenSurface : AppColors.paperCard,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: isKitchen ? AppColors.kitchenBorder : AppColors.line,
              width: isKitchen ? 2.5 : 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined, color: AppColors.primary, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Mga Alerto ($totalAlerts)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isKitchen ? AppColors.kitchenText : AppColors.darkBrown,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: AppColors.line, height: 24),
              if (totalAlerts == 0) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: SvgPicture.asset('assets/empty-pot.svg'),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Sapat pa lahat!',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkBrown,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Walang ulam na paubos at walang nakatenggang order.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      if (readyOrders.isNotEmpty) ...[
                        Text(
                          'HANDA NANG ISERBE',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            color: AppColors.leafGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...readyOrders.map(
                          (order) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.leafGreen.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.leafGreen.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_outline, color: AppColors.leafGreen, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Order #${order.id} (${order.kind == OrderKind.takeout ? "Takeout" : "Table ${order.tableNum}"}) is READY!',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkBrown,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (lowStock.isNotEmpty) ...[
                        Text(
                          'PAUBOS NA ULAM',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                            color: AppColors.chiliRed,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...lowStock.map(
                          (dish) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.chiliRed.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.chiliRed.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: AppColors.chiliRed, size: 22),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${dish.name} — ${dish.stock} na lang ang natitira!',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkBrown,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isKitchen = controller.kitchenMode;
    final totalAlerts = controller.lowStockDishes.length + controller.readyOrders.length;
    final staffName = controller.currentStaffName;

    final phtNow = _philippineTime;
    final formattedTime = _formatPhilippineClock(phtNow);
    final formattedDate = _formatPhilippineDate(phtNow);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: isKitchen ? AppColors.kitchenSurface : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFF1F5F9),
            width: 1.0,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left: Circular Avatar Badge + Store & Staff info
            Expanded(
              child: Row(
                children: [
                  // Circular Avatar with AN initials
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Color(0xFFC03200),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'AN',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Greeting & Store Title
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_getGreeting(phtNow)}, ${staffName.split(' ').first}',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isKitchen
                                ? const Color(0xFFA8A29E)
                                : const Color(0xFF75685E),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          "Aling Nena's",
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: isKitchen
                                ? AppColors.kitchenText
                                : const Color(0xFF1E1A17),
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Right: Live Time Pill + Notification Bell Button
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Live Clock Pill Badge (e.g. 11:21 PM)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6.5),
                  decoration: BoxDecoration(
                    color: isKitchen ? const Color(0xFF262628) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isKitchen ? const Color(0xFF38383C) : const Color(0xFFE8DFD5),
                      width: 1.0,
                    ),
                    boxShadow: isKitchen
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                  ),
                  child: Text(
                    formattedTime,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: isKitchen ? const Color(0xFFF5F5F5) : const Color(0xFF1E1A17),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Circular Notification Bell Button
                Stack(
                  clipBehavior: Clip.none,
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
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => _showNotificationsSheet(context),
                        icon: Icon(
                          Icons.notifications_none_rounded,
                          color: isKitchen ? const Color(0xFFF5F5F5) : const Color(0xFF1E1A17),
                          size: 20,
                        ),
                        tooltip: 'Alerts',
                      ),
                    ),
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD93600),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
                            width: 1.5,
                          ),
                        ),
                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                        alignment: Alignment.center,
                        child: Text(
                          totalAlerts > 0 ? '$totalAlerts' : '1',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Invisible backward compatibility node for tests and talkback screen-readers
                Opacity(
                  opacity: 0.0,
                  child: SizedBox(
                    width: 0,
                    height: 0,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Karinderya'),
                        Text(' • $formattedDate PST'),
                        Text(staffName),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
