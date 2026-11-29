import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/dish.dart';
import '../../theme/app_theme.dart';

class DishCard extends StatelessWidget {
  final Dish dish;
  final KarinderyaController controller;

  const DishCard({
    super.key,
    required this.dish,
    required this.controller,
  });

  void _handleAddToCart(BuildContext context) {
    final success = controller.addToCart(dish);
    if (success) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                '${dish.name} idinagdag sa order!',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: AppColors.leafGreen,
          duration: const Duration(milliseconds: 1400),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else {
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                'Ubos na po ang ${dish.name}.',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: AppColors.chiliRed,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _showDishActionMenu(BuildContext context) {
    final isKitchen = controller.kitchenMode;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (dialogCtx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isKitchen ? const Color(0xFF38383C) : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                dish.name,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isKitchen ? Colors.white : const Color(0xFF1E1A17),
                ),
              ),
              const SizedBox(height: 16),
              Material(
                color: Colors.transparent,
                child: ListTile(
                  leading: Icon(
                    dish.isSoldOut ? Icons.check_circle_outline : Icons.block,
                    color: dish.isSoldOut ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                  ),
                  title: Text(
                    dish.isSoldOut ? 'I-marka bilang Available' : 'I-marka bilang Sold Out',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w600,
                      color: isKitchen ? Colors.white : null,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(dialogCtx);
                    controller.toggleDishAvailability(dish.id);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKitchen = controller.kitchenMode;
    final isSoldOut = dish.isSoldOut;
    final ratio = dish.stockRatio;
    final isLowStock = !isSoldOut && (ratio <= 0.25 || dish.stock <= 5);

    // Cart quantity for this dish
    final cartItemIndex = controller.cart.indexWhere((item) => item.dish.id == dish.id);
    final cartQuantity = cartItemIndex >= 0 ? controller.cart[cartItemIndex].quantity : 0;
    final isInCart = cartQuantity > 0;

    // Progress bar color
    final progressColor = isSoldOut
        ? const Color(0xFFDC2626)
        : (isLowStock ? const Color(0xFFD97706) : const Color(0xFF16A34A));

    return Opacity(
      opacity: isSoldOut ? 0.65 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: isKitchen ? AppColors.kitchenSurface : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isInCart
                ? const Color(0xFFD93600)
                : (isKitchen ? AppColors.kitchenBorder : const Color(0xFFE2E8F0)),
            width: isInCart ? 1.6 : (isKitchen ? 2.0 : 1.0),
          ),
          boxShadow: isKitchen
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Quantity Badge (Left) + More Options Button (Right)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isInCart)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD93600),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$cartQuantity×',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 24, height: 24),

                // More Options ••• Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showDishActionMenu(context),
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isKitchen ? const Color(0xFF2B2B2E) : const Color(0xFFEFF2F6),
                        shape: BoxShape.circle,
                        border: isKitchen
                            ? Border.all(color: const Color(0xFF38383C), width: 1.0)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.more_horiz_rounded,
                        color: isKitchen ? const Color(0xFFF5F5F5) : const Color(0xFF64748B),
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),

            // Centered Dish Photo / SVG Illustration (View-only for staff)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Builder(
                    builder: (context) {
                      final imagePath = dish.photoUrl ?? dish.image;
                      if (imagePath.endsWith('.svg')) {
                        return SvgPicture.asset(
                          imagePath,
                          fit: BoxFit.contain,
                        );
                      }
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => SvgPicture.asset(
                            dish.image.endsWith('.svg') ? dish.image : 'assets/adobo.svg',
                            fit: BoxFit.contain,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Dish Name
            Text(
              dish.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
              ),
            ),
            const SizedBox(height: 6),

            // Stock Count & Percentage Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left: Stock ratio
                Expanded(
                  child: isSoldOut
                      ? Text(
                          'Sold out',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFDC2626),
                          ),
                        )
                      : isLowStock
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  color: Color(0xFFD97706),
                                  size: 13,
                                ),
                                const SizedBox(width: 2),
                                Flexible(
                                  child: Text(
                                    '${dish.stock} / ${dish.cap} left',
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isKitchen ? const Color(0xFFFBBF24) : const Color(0xFF92400E),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              '${dish.stock} / ${dish.cap} left',
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                              ),
                            ),
                ),
                const SizedBox(width: 4),

                // Right: Percentage
                Text(
                  '${(ratio * 100).round()}%',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: progressColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),

            // Linear Stock Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: isSoldOut ? 0.0 : ratio,
                minHeight: 5,
                backgroundColor: isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFE2E8F0),
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            const SizedBox(height: 10),

            // Bottom Row: Price & Circular Orange + Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '₱${dish.price.toStringAsFixed(0)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isSoldOut ? null : () => _handleAddToCart(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isSoldOut ? const Color(0xFFCBD5E1) : const Color(0xFFD93600),
                        shape: BoxShape.circle,
                        boxShadow: isSoldOut
                            ? null
                            : [
                                BoxShadow(
                                  color: const Color(0xFFD93600).withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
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
