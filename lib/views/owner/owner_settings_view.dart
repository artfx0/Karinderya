import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/food_category.dart';
import '../../theme/app_theme.dart';

/// Owner-only Settings screen with Food Types management and
/// non-editable Terms & Conditions.
class OwnerSettingsView extends StatelessWidget {
  final KarinderyaController controller;

  const OwnerSettingsView({super.key, required this.controller});

  static const String _termsUpdated = 'Effective Date: December 2026';

  static const List<({String title, String body})> _termsSections = [
    (
      title: '1. Owner Account & Store Governance',
      body:
          'The Owner account holds sole authority over menu pricing, food types, '
          'staff registration approvals, void PIN authorization, and store-wide sales reports. '
          'Keep your Owner credentials and void PIN confidential at all times.',
    ),
    (
      title: '2. Staff Access & Accountability',
      body:
          'Approved staff members may record customer orders, process cash or digital payments, '
          'and log utang transactions under their active shift. All voided orders require '
          'explicit Owner PIN verification and are logged with timestamps.',
    ),
    (
      title: '3. Menu, Inventory & Utang Records',
      body:
          'Stock counts, daily cooked caps, and utang balances are maintained as operational '
          'store records for Aling Nena\'s Karinderiya. The Owner is responsible for verifying '
          'end-of-day cash drawer reconciliation against recorded sales.',
    ),
    (
      title: '4. Read-Only Policy Notice',
      body:
          'These Terms & Conditions are fixed system policies for Karinderiya POS usage and '
          'cannot be modified or edited within the application.',
    ),
  ];

  void _showCategoryFormDialog(
    BuildContext context, {
    FoodCategoryItem? existing,
  }) {
    final textController = TextEditingController(text: existing?.name ?? '');
    String? errorText;
    final isKitchen = controller.kitchenMode;
    final isEditing = existing != null;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          return AlertDialog(
            backgroundColor: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Text(
              isEditing ? 'Edit Food Type' : 'Add Food Type',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: textController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                  ),
                  decoration: InputDecoration(
                    labelText: 'Food Type Name',
                    hintText: 'e.g., Desserts, Merienda, Grill',
                    filled: true,
                    fillColor: isKitchen ? const Color(0xFF262628) : const Color(0xFFFAF5EE),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFEDE4DA)),
                    ),
                    errorText: errorText,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC23500),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  final error = isEditing
                      ? controller.renameFoodCategory(existing.id, textController.text)
                      : controller.addFoodCategory(textController.text);

                  if (error != null) {
                    setDialogState(() => errorText = error);
                    return;
                  }

                  Navigator.pop(dialogCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEditing
                            ? 'Food type updated!'
                            : '"${textController.text.trim()}" added to food types!',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: AppColors.leafGreen,
                    ),
                  );
                },
                child: Text(
                  isEditing ? 'Save' : 'Add',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleDeleteCategory(BuildContext context, FoodCategoryItem cat) {
    final error = controller.deleteFoodCategory(cat.id);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)),
          backgroundColor: AppColors.chiliRed,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${cat.name}" removed.',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF1E1A17),
      ),
    );
  }

  void _showFullTermsSheet(BuildContext context) {
    final isKitchen = controller.kitchenMode;
    final titleColor = isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17);
    final mutedColor = isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.78),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(
            color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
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
                    color: const Color(0xFFEDE4DA),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Terms & Conditions',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                  ),
                  _buildReadOnlyBadge(isKitchen),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _termsUpdated,
                style: GoogleFonts.plusJakartaSans(fontSize: 12, color: mutedColor),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final section in _termsSections) ...[
                        Text(
                          section.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          section.body,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            height: 1.45,
                            color: mutedColor,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E1A17),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Close',
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyBadge(bool isKitchen) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isKitchen ? const Color(0xFF262628) : const Color(0xFFFAF5EE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isKitchen ? const Color(0xFF38383C) : const Color(0xFFEDE4DA),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 12,
            color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
          ),
          const SizedBox(width: 4),
          Text(
            'Read-only',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isKitchen = controller.kitchenMode;
    final titleColor = isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17);
    final mutedColor = isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E);
    final cardColor = isKitchen ? AppColors.kitchenSurface : Colors.white;
    final borderColor = isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA);
    final categories = controller.foodCategories;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header
            Text(
              'Settings',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: titleColor,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Store preferences, food types & policies',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: mutedColor,
              ),
            ),
            const SizedBox(height: 18),

            // Section 1: Types of Food
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor, width: isKitchen ? 2 : 1),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Types of Food',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${categories.length} active categories',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _showCategoryFormDialog(context),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFC23500),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFC23500).withValues(alpha: 0.28),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add, color: Colors.white, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  'Add Type',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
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
                  Divider(color: borderColor, height: 1),
                  const SizedBox(height: 6),

                  for (int i = 0; i < categories.length; i++) ...[
                    Builder(
                      builder: (context) {
                        final cat = categories[i];
                        final dishCount = controller.getTotalDishCountForCategoryId(cat.id);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: isKitchen ? const Color(0xFF262628) : const Color(0xFFFFF0E8),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.restaurant_menu_rounded,
                                  size: 17,
                                  color: Color(0xFFC23500),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            cat.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: titleColor,
                                            ),
                                          ),
                                        ),
                                        if (cat.isDefault) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isKitchen
                                                  ? const Color(0xFF262628)
                                                  : const Color(0xFFFAF5EE),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'Default',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: mutedColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    Text(
                                      '$dishCount ${dishCount == 1 ? 'item' : 'items'}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: mutedColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Rename ${cat.name}',
                                icon: Icon(Icons.edit_outlined, size: 18, color: mutedColor),
                                onPressed: () => _showCategoryFormDialog(context, existing: cat),
                              ),
                              if (!cat.isDefault)
                                IconButton(
                                  tooltip: 'Delete ${cat.name}',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 19,
                                    color: AppColors.chiliRed,
                                  ),
                                  onPressed: () => _handleDeleteCategory(context, cat),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                    if (i < categories.length - 1) Divider(color: borderColor, height: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Section 2: Terms & Conditions (Non-Editable)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor, width: isKitchen ? 2 : 1),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Terms & Conditions',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                      ),
                      _buildReadOnlyBadge(isKitchen),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _termsUpdated,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: mutedColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isKitchen ? const Color(0xFF262628) : const Color(0xFFFAF5EE),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < _termsSections.length; i++) ...[
                          Text(
                            _termsSections[i].title,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _termsSections[i].body,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              height: 1.45,
                              color: mutedColor,
                            ),
                          ),
                          if (i < _termsSections.length - 1) const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _showFullTermsSheet(context),
                      icon: const Icon(
                        Icons.article_outlined,
                        size: 16,
                        color: Color(0xFFC23500),
                      ),
                      label: Text(
                        'View Full Terms',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFC23500),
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
}
