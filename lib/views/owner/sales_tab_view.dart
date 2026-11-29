import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../widgets/dashboard_live_clock.dart';
import 'sales_detail_report_view.dart';

class SalesTabView extends StatefulWidget {
  final KarinderyaController controller;

  const SalesTabView({super.key, required this.controller});

  @override
  State<SalesTabView> createState() => _SalesTabViewState();
}

class _SalesTabViewState extends State<SalesTabView> {
  final TextEditingController _cashCountController = TextEditingController();
  int _selectedFilterIndex = 0; // 0: Ngayon, 1: Kahapon, 2: 7 araw, 3: Buwan

  @override
  void dispose() {
    _cashCountController.dispose();
    super.dispose();
  }

  void _showEditGoalDialog(BuildContext context) {
    final goalController = TextEditingController(
      text: widget.controller.dailyGoal.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: widget.controller.kitchenMode ? const Color(0xFF1E1E20) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'I-set ang Daily Sales Goal',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: widget.controller.kitchenMode ? AppColors.kitchenText : const Color(0xFF1E1A17),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Target na benta sa araw na ito:',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: widget.controller.kitchenMode ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: goalController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: '₱ ',
                filled: true,
                fillColor: const Color(0xFFFBF7F2),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Kanselahin'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC03200),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final newGoal = double.tryParse(goalController.text.trim()) ?? widget.controller.dailyGoal;
              widget.controller.updateDailyGoal(newGoal);
              Navigator.pop(ctx);
            },
            child: const Text('I-save'),
          ),
        ],
      ),
    );
  }

  String _formatPhilippineDateLong(DateTime dt) {
    const tagalogDays = ['Lunes', 'Martes', 'Miyerkules', 'Huwebes', 'Biyernes', 'Sabado', 'Linggo'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dayName = tagalogDays[dt.weekday - 1];
    final monthName = months[dt.month - 1];
    return '$dayName · $monthName ${dt.day}, ${dt.year}';
  }

  void _openReactiveCalendarSheet(BuildContext context) {
    final controller = widget.controller;
    final isKitchen = controller.kitchenMode;
    final now = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(
          color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(
            color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
            width: 1.0,
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8DFD5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Pumili ng Petsa ng Benta',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(ctx),
                      tooltip: 'Isara',
                    ),
                  ],
                ),
              ),
              Theme(
                data: Theme.of(ctx).copyWith(
                  colorScheme: ColorScheme.light(
                    primary: const Color(0xFFC03200),
                    onPrimary: Colors.white,
                    surface: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
                    onSurface: const Color(0xFF1E1A17),
                  ),
                ),
                child: CalendarDatePicker(
                  initialDate: controller.selectedSalesDate,
                  firstDate: DateTime(2024, 1, 1),
                  lastDate: DateTime(now.year, now.month, now.day),
                  onDateChanged: (pickedDate) {
                    controller.setSalesDate(pickedDate);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isKitchen = controller.kitchenMode;
    final selectedDate = controller.selectedSalesDate;
    final isToday = controller.isSelectedSalesDateToday;

    // Date-Scoped Reactive Sales Calculations
    final activeOrders = controller.ordersForSelectedDate;
    final totalSales = controller.totalSalesForSelectedDate;
    final cashSales = controller.cashSalesForSelectedDate;
    final activeUtangTotal = controller.customers.fold(0.0, (sum, c) => sum + c.balance);
    final topDish = controller.topDishForSelectedDate;

    final goal = controller.dailyGoal;
    final goalRatio = (totalSales / goal).clamp(0.0, 1.0);

    // Dine-In vs Takeout
    final dineInCount = activeOrders.where((o) => o.kind == OrderKind.dineIn).length;
    final takeoutCount = activeOrders.where((o) => o.kind == OrderKind.takeout).length;
    final totalOrdersCount = activeOrders.length;
    final dineInPercent = totalOrdersCount > 0 ? (dineInCount / totalOrdersCount * 100).round() : 75;
    final takeoutPercent = 100 - dineInPercent;

    // Cash Count Calculation
    final countedCash = double.tryParse(_cashCountController.text.trim()) ?? cashSales;
    final diff = countedCash - cashSales;

    // Standard Box Shadow for Cards
    final cardBoxShadow = isKitchen
        ? null
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BOX 1: Clock, Date & Time Range Filter Card with Shadow
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                  width: 1.0,
                ),
                boxShadow: cardBoxShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Big Time + Date Subtitle on Left, Peach Calendar Button on Right
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DashboardLiveClock(
                              isKitchen: isKitchen,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatPhilippineDateLong(selectedDate),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isToday) ...[
                        TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFC03200).withValues(alpha: 0.12),
                            foregroundColor: const Color(0xFFC03200),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                          onPressed: () {
                            setState(() => _selectedFilterIndex = 0);
                            controller.setSalesDate(DateTime.now());
                          },
                          child: Text(
                            'Today',
                            style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      // Peach Calendar Button
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _openReactiveCalendarSheet(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF0E8),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.calendar_month,
                              color: Color(0xFFC03200),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Bottom Filter Capsules Row: Ngayon, Kahapon, 7 araw, Buwan
                  Row(
                    children: [
                      _buildRangeFilterTab(
                        label: 'Ngayon',
                        isSelected: isToday && _selectedFilterIndex == 0,
                        onTap: () {
                          setState(() => _selectedFilterIndex = 0);
                          controller.setSalesDate(DateTime.now());
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildRangeFilterTab(
                        label: 'Kahapon',
                        isSelected: _selectedFilterIndex == 1,
                        onTap: () {
                          setState(() => _selectedFilterIndex = 1);
                          controller.setSalesDate(DateTime.now().subtract(const Duration(days: 1)));
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildRangeFilterTab(
                        label: '7 araw',
                        isSelected: _selectedFilterIndex == 2,
                        onTap: () {
                          setState(() => _selectedFilterIndex = 2);
                        },
                      ),
                      const SizedBox(width: 8),
                      _buildRangeFilterTab(
                        label: 'Buwan',
                        isSelected: _selectedFilterIndex == 3,
                        onTap: () {
                          setState(() => _selectedFilterIndex = 3);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // BOX 2: Hero Sales Card with Goal Ring and Shadow
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SalesDetailReportView(controller: controller),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: isKitchen
                      ? null
                      : const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFD63B00),
                            Color(0xFFC03200),
                            Color(0xFF9E2300),
                          ],
                          stops: [0.0, 0.45, 1.0],
                        ),
                  color: isKitchen ? AppColors.kitchenBorder : null,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: isKitchen
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(0xFFC03200).withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  isToday ? "Today's sales" : "Sales • Today's sales",
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.92),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '₱${totalSales.toStringAsFixed(0)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.receipt_long, color: Colors.white, size: 13),
                                const SizedBox(width: 5),
                                Text(
                                  '$totalOrdersCount orders recorded',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Goal Progress Ring
                    InkWell(
                      onTap: () => _showEditGoalDialog(context),
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        width: 76,
                        height: 76,
                        padding: const EdgeInsets.all(4),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 68,
                              height: 68,
                              child: CircularProgressIndicator(
                                value: goalRatio,
                                strokeWidth: 7,
                                backgroundColor: Colors.white.withValues(alpha: 0.25),
                                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${(goalRatio * 100).round()}%',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'of ${(goal / 1000).toStringAsFixed(1)}k',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // BOX 3: Best Seller Card ("PINAKA-MABENTA") with Shadow
            InkWell(
              onTap: () => controller.setOwnerTabIndex(1),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                    width: 1.0,
                  ),
                  boxShadow: cardBoxShadow,
                ),
                child: Row(
                  children: [
                    // Green Avatar circle with Steamed Rice / Bowl Icon
                    Container(
                      width: 50,
                      height: 50,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: SvgPicture.asset('assets/rice.svg'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Color(0xFFE05300), size: 14),
                              const SizedBox(width: 3),
                              Text(
                                'PINAKA-MABENTA',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFFE05300),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            topDish?.name ?? 'Steamed Rice',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                            ),
                          ),
                          Text(
                            topDish != null
                                ? '${topDish.count} orders served · ₱ ${topDish.revenue.toStringAsFixed(0)} total'
                                : '7 orders served · ₱ 140 total',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF75685E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFFA89F97), size: 22),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // BOX 4: Inventory / Paubos na Card with Shadow
            InkWell(
              onTap: () => controller.setOwnerTabIndex(1),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                    width: 1.0,
                  ),
                  boxShadow: cardBoxShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Imbentaryo / Paubos na:',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6F6862),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Color(0xFFA89F97), size: 22),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (controller.lowStockDishes.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF5ED),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_rounded, color: Color(0xFF1B7F39), size: 15),
                            const SizedBox(width: 6),
                            Text(
                              'Sapat pa lahat ng ulam',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1B7F39),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: controller.lowStockDishes.map((dish) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Chip(
                                avatar: const Icon(Icons.warning_amber_rounded, color: AppColors.chiliRed, size: 16),
                                label: Text('${dish.name}: ${dish.stock} left'),
                                backgroundColor: AppColors.chiliRed.withValues(alpha: 0.1),
                                side: BorderSide(color: AppColors.chiliRed.withValues(alpha: 0.3)),
                                labelStyle: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.chiliRed,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // BOX 5 & 6: Cash Sales and Active Utang Row with Shadow
            Row(
              children: [
                // Cash Sales Card
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SalesDetailReportView(
                            controller: controller,
                            focusMethod: PaymentMethod.cash,
                            title: 'Cash Sales Report',
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                          width: 1.0,
                        ),
                        boxShadow: cardBoxShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Cash Sales',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF75685E),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.chevron_right, size: 15, color: Color(0xFFA89F97)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '₱ ${cashSales.toStringAsFixed(0)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1B7F39),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Active Utang Card
                Expanded(
                  child: InkWell(
                    onTap: () => controller.setOwnerTabIndex(3),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                          width: 1.0,
                        ),
                        boxShadow: cardBoxShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Active Utang',
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF75685E),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.chevron_right, size: 15, color: Color(0xFFA89F97)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '₱ ${activeUtangTotal.toStringAsFixed(0)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFFC03200),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // BOX 7: Weekly Sales Bar Chart with Shadow
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                  width: 1.0,
                ),
                boxShadow: cardBoxShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Benta Ngayong Linggo',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Weekly sales',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF75685E),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _buildWeeklyBar('Mon', 0.45, false, '₱ 2.2k')),
                      Expanded(child: _buildWeeklyBar('Tue', 0.60, false, '₱ 3.0k')),
                      Expanded(child: _buildWeeklyBar('Wed', 0.55, false, '₱ 2.8k')),
                      Expanded(child: _buildWeeklyBar('Thu', 0.70, false, '₱ 3.5k')),
                      Expanded(child: _buildWeeklyBar('Fri', 0.85, false, '₱ 4.2k')),
                      Expanded(child: _buildWeeklyBar('Sat', 0.95, false, '₱ 4.8k')),
                      Expanded(child: _buildWeeklyBar('Sun', goalRatio > 0.3 ? goalRatio : 0.35, true, 'Today')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // BOX 8: Dine-in laban sa Takeout with Shadow
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                  width: 1.0,
                ),
                boxShadow: cardBoxShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dine-in laban sa Takeout',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: Row(
                      children: [
                        Expanded(
                          flex: dineInPercent,
                          child: Container(
                            height: 14,
                            color: const Color(0xFFBA3400),
                          ),
                        ),
                        Expanded(
                          flex: takeoutPercent,
                          child: Container(
                            height: 14,
                            color: const Color(0xFFF2B705),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: const Color(0xFFBA3400),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Dine-In · $dineInPercent%',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E1A17),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$dineInCount orders',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF75685E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2B705),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Takeout · $takeoutPercent%',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E1A17),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$takeoutCount ${takeoutCount == 1 ? 'order' : 'orders'}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF75685E),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // BOX 9: Cash Count Reconciliation Card with Shadow
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                  width: 1.0,
                ),
                boxShadow: cardBoxShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Cash Count Reconciliation',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildReconciliationBadge(diff),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Inaasahang cash sa drawer',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF75685E),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '₱ ${cashSales.toStringAsFixed(0)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: isKitchen ? const Color(0xFF262628) : const Color(0xFFFAF5EE),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isKitchen ? const Color(0xFF38383C) : const Color(0xFFE8DFD5),
                        width: 1.0,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    child: TextField(
                      controller: _cashCountController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Ilagay ang aktwal na nabilang na cash',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: const Color(0xFF8C827A),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeFilterTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFBA3400) : const Color(0xFFF9F5EF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected ? const Color(0xFFBA3400) : const Color(0xFFE8DFD5),
                width: 1.0,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF4A403A),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyBar(String day, double ratio, bool isToday, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isToday)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFC03200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Today',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF75685E),
              ),
            ),
          ),
        Container(
          width: 22,
          height: 85 * ratio,
          decoration: BoxDecoration(
            color: isToday ? const Color(0xFFC03200) : const Color(0xFFF3C76D),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          day,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            color: isToday ? const Color(0xFFC03200) : const Color(0xFF1E1A17),
          ),
        ),
      ],
    );
  }

  Widget _buildReconciliationBadge(double diff) {
    if (diff == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF5ED),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Balanced',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1B7F39),
          ),
        ),
      );
    } else if (diff > 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Over by ₱${diff.toStringAsFixed(0)}',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFB78103),
          ),
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Short by ₱${(-diff).toStringAsFixed(0)}',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFC03200),
          ),
        ),
      );
    }
  }
}
