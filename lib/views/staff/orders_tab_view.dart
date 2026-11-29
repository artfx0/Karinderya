import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';

class OrdersTabView extends StatelessWidget {
  final KarinderyaController controller;

  const OrdersTabView({super.key, required this.controller});

  Color _getPaymentBadgeBg(PaymentStatus payStatus) {
    switch (payStatus) {
      case PaymentStatus.paid:
        return const Color(0xFFE8F5E9);
      case PaymentStatus.unpaid:
        return const Color(0xFFFFF8E1);
      case PaymentStatus.onDebt:
        return const Color(0xFFFFEBEE);
    }
  }

  Color _getPaymentBadgeColor(PaymentStatus payStatus) {
    switch (payStatus) {
      case PaymentStatus.paid:
        return const Color(0xFF1B7F39);
      case PaymentStatus.unpaid:
        return const Color(0xFFB78103);
      case PaymentStatus.onDebt:
        return const Color(0xFFC03200);
    }
  }

  String _getPaymentBadgeText(PaymentStatus payStatus) {
    switch (payStatus) {
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.unpaid:
        return 'Unpaid';
      case PaymentStatus.onDebt:
        return 'On debt';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isKitchen = controller.kitchenMode;
    final currentStatus = controller.selectedOrderTab;
    final orders = controller.ordersBySelectedStatus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header: "Orders" on left, "Today" on right
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Orders',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                'Today',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
                ),
              ),
            ],
          ),
        ),

        // Segmented Status Bar Capsule (Preparing, Ready, Served)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFE8DFD5),
                width: 1.0,
              ),
              boxShadow: isKitchen
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            child: Row(
              children: [
                _buildSegmentTab(
                  status: OrderStatus.preparing,
                  title: 'Preparing',
                  count: controller.getOrderCountByStatus(OrderStatus.preparing),
                  isSelected: currentStatus == OrderStatus.preparing,
                  isKitchen: isKitchen,
                ),
                _buildSegmentTab(
                  status: OrderStatus.ready,
                  title: 'Ready',
                  count: controller.getOrderCountByStatus(OrderStatus.ready),
                  isSelected: currentStatus == OrderStatus.ready,
                  isKitchen: isKitchen,
                ),
                _buildSegmentTab(
                  status: OrderStatus.served,
                  title: 'Served',
                  count: controller.getOrderCountByStatus(OrderStatus.served),
                  isSelected: currentStatus == OrderStatus.served,
                  isKitchen: isKitchen,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Orders List or Empty State
        Expanded(
          child: orders.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: SvgPicture.asset('assets/empty-pot.svg'),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No orders yet',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'New orders will show up here as they come in.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                            color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: orders.length + 1, // +1 for the footer note
                  itemBuilder: (context, index) {
                    if (index == orders.length) {
                      // End-of-list footer message
                      return Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 20),
                        child: Center(
                          child: Text(
                            "That's everything for now. New orders will show up here.",
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w400,
                              color: isKitchen ? const Color(0xFF888888) : const Color(0xFF8C827A),
                            ),
                          ),
                        ),
                      );
                    }

                    final order = orders[index];
                    final payBadgeBg = _getPaymentBadgeBg(order.payStatus);
                    final payBadgeColor = _getPaymentBadgeColor(order.payStatus);
                    final payBadgeText = _getPaymentBadgeText(order.payStatus);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                          width: 1.0,
                        ),
                        boxShadow: isKitchen
                            ? null
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header: Order ID + Table Badge + Payment Badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      'Order #${order.id}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF0E8),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        order.kind == OrderKind.takeout
                                            ? 'Takeout'
                                            : 'Table ${order.tableNum.toString().padLeft(2, '0')}',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFFC03200),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Payment Status Badge with dot bullet
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: payBadgeBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: payBadgeColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      payBadgeText,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: payBadgeColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // Item list: dish name on left, plain text 'x1' on right (NO background box)
                          ...order.items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.dish.name,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'x${item.quantity}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFC03200),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 2),

                          // Thin divider
                          Divider(
                            color: isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFEFE8DF),
                            thickness: 1,
                            height: 16,
                          ),

                          const SizedBox(height: 4),

                          // Total row: "Total · 2 items" on left, "₱ 110" on right
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Total · ${order.totalItemCount} ${order.totalItemCount == 1 ? 'item' : 'items'}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF6F6862),
                                ),
                              ),
                              Text(
                                '₱ ${order.total.toStringAsFixed(0)}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w800,
                                  color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                                ),
                              ),
                            ],
                          ),

                          // Action button: solid green "Mark Ready" or orange "Mark Served"
                          if (order.status == OrderStatus.preparing || order.status == OrderStatus.ready) ...[
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: SizedBox(
                                height: 38,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: order.status == OrderStatus.preparing
                                        ? const Color(0xFF1B7F39)
                                        : const Color(0xFFC03200),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: Icon(
                                    order.status == OrderStatus.preparing
                                        ? Icons.check_rounded
                                        : Icons.done_all_rounded,
                                    size: 17,
                                  ),
                                  label: Text(
                                    order.status == OrderStatus.preparing ? 'Mark Ready' : 'Mark Served',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  onPressed: () {
                                    final nextStatus =
                                        order.status == OrderStatus.preparing ? 'Ready' : 'Served';
                                    controller.advanceOrderStatus(order.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Order #${order.id} is now $nextStatus!'),
                                        backgroundColor: order.status == OrderStatus.preparing
                                            ? const Color(0xFF1B7F39)
                                            : const Color(0xFFC03200),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSegmentTab({
    required OrderStatus status,
    required String title,
    required int count,
    required bool isSelected,
    required bool isKitchen,
  }) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => controller.setSelectedOrderTab(status),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFC03200) : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected
                        ? Colors.white
                        : (isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF4A403A)),
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  width: 19,
                  height: 19,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : (isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFF0E8DF)),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$count',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? const Color(0xFFC03200)
                          : (isKitchen ? Colors.white70 : const Color(0xFF75685E)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
