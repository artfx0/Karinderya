import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../models/dish.dart';
import '../../theme/app_theme.dart';
import 'dish_camera_view.dart';

class MenuSetupView extends StatefulWidget {
  final KarinderyaController controller;

  const MenuSetupView({super.key, required this.controller});

  @override
  State<MenuSetupView> createState() => _MenuSetupViewState();
}

class _MenuSetupViewState extends State<MenuSetupView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.controller.ownerMenuSearchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _sortLabel(OwnerMenuSortOption option) {
    switch (option) {
      case OwnerMenuSortOption.defaultOrder:
        return 'Default Order';
      case OwnerMenuSortOption.nameAZ:
        return 'Pangalan (A–Z)';
      case OwnerMenuSortOption.priceLowToHigh:
        return 'Presyo: Mababa–Mataas';
      case OwnerMenuSortOption.priceHighToLow:
        return 'Presyo: Mataas–Mababa';
      case OwnerMenuSortOption.stockLowToHigh:
        return 'Stock: Paubos Una';
      case OwnerMenuSortOption.stockHighToLow:
        return 'Stock: Pinakamarami';
    }
  }

  String _availabilityLabel(OwnerMenuAvailabilityFilter filter) {
    switch (filter) {
      case OwnerMenuAvailabilityFilter.all:
        return 'Lahat';
      case OwnerMenuAvailabilityFilter.availableOnly:
        return 'Available Lang';
      case OwnerMenuAvailabilityFilter.soldOutOnly:
        return 'Sold Out Lang';
    }
  }

  void _openCamera(BuildContext context, Dish dish) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DishCameraView(
          dish: dish,
          controller: widget.controller,
        ),
      ),
    );
  }

  void _showFilterSortSheet(BuildContext context) {
    final controller = widget.controller;
    final isKitchen = controller.kitchenMode;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
                        color: const Color(0xFFEDE4DA),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Ayusin at Salain (Sort & Filter)',
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                          ),
                        ),
                      ),
                      if (controller.hasActiveOwnerMenuFilter)
                        TextButton(
                          onPressed: () {
                            controller.resetOwnerMenuFilters();
                            setSheetState(() {});
                          },
                          child: Text(
                            'I-reset',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFC23500),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Ayos ng Listahan (Sort By)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF75685E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: OwnerMenuSortOption.values.map((option) {
                      final isSelected = controller.ownerMenuSort == option;
                      return ChoiceChip(
                        label: Text(_sortLabel(option)),
                        selected: isSelected,
                        selectedColor: const Color(0xFFC23500),
                        backgroundColor: isKitchen ? const Color(0xFF262628) : const Color(0xFFFAF5EE),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : const Color(0xFF1E1A17),
                        ),
                        onSelected: (_) {
                          controller.setOwnerMenuSort(option);
                          setSheetState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Katayuan (Availability)',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF75685E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: OwnerMenuAvailabilityFilter.values.map((filter) {
                      final isSelected = controller.ownerMenuAvailability == filter;
                      return ChoiceChip(
                        label: Text(_availabilityLabel(filter)),
                        selected: isSelected,
                        selectedColor: const Color(0xFFC23500),
                        backgroundColor: isKitchen ? const Color(0xFF262628) : const Color(0xFFFAF5EE),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : const Color(0xFF1E1A17),
                        ),
                        onSelected: (_) {
                          controller.setOwnerMenuAvailability(filter);
                          setSheetState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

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
                      child: const Text('Tapos na'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddDishDialog(BuildContext context) {
    final controller = widget.controller;
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final capController = TextEditingController(text: '15');
    final categories = controller.foodCategories;
    String selectedCategoryId = categories.any((c) => c.id == controller.ownerMenuCategoryId)
        ? controller.ownerMenuCategoryId
        : categories.first.id;
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: BoxDecoration(
              color: controller.kitchenMode ? const Color(0xFF1E1E20) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(
                color: controller.kitchenMode ? const Color(0xFF2E2E32) : const Color(0xFFEDE4DA),
                width: 1.0,
              ),
            ),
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
                const SizedBox(height: 16),
                Text(
                  'Magdagdag ng Bagong Ulam / Produkto',
                  style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Pangalan ng Ulam (Dish Name)',
                    filled: true,
                    fillColor: const Color(0xFFFAF5EE),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Presyo (₱)',
                          filled: true,
                          fillColor: const Color(0xFFFAF5EE),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: capController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Cooked Today (Cap)',
                          filled: true,
                          fillColor: const Color(0xFFFAF5EE),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: selectedCategoryId,
                  decoration: InputDecoration(
                    labelText: 'Kategorya (Category)',
                    filled: true,
                    fillColor: const Color(0xFFFAF5EE),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat.id,
                      child: Text(cat.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setSheetState(() => selectedCategoryId = val);
                    }
                  },
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: GoogleFonts.plusJakartaSans(color: AppColors.chiliRed, fontSize: 12)),
                ],
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC23500),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    onPressed: () {
                      final name = nameController.text.trim();
                      final price = double.tryParse(priceController.text.trim());
                      final cap = int.tryParse(capController.text.trim()) ?? 15;

                      if (name.isEmpty || price == null || price <= 0) {
                        setSheetState(() {
                          error = 'Paki-kumpleto po ang tamang pangalan at presyo.';
                        });
                        return;
                      }

                      final chosenCategory =
                          categories.where((c) => c.id == selectedCategoryId).firstOrNull;
                      controller.addDish(
                        Dish(
                          id: 'dish-${DateTime.now().millisecondsSinceEpoch}',
                          name: name,
                          price: price,
                          category: chosenCategory?.legacyCategory ?? DishCategory.ulam,
                          categoryId: selectedCategoryId,
                          stock: cap,
                          cap: cap,
                          image: 'assets/adobo.svg',
                          photoUrl: 'assets/adobo.svg',
                          isAvailable: true,
                        ),
                      );
                      controller.setOwnerMenuCategoryId(selectedCategoryId);

                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '$name idinagdag sa ${controller.getCategoryLabel(selectedCategoryId)}!',
                          ),
                          backgroundColor: const Color(0xFF1B7F39),
                        ),
                      );
                    },
                    child: const Text('I-save ang Ulam'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: const Color(0xFFEDE4DA),
              width: 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 16,
            color: const Color(0xFFC23500),
          ),
        ),
      ),
    );
  }

  Color _getDishRimColor(String name) {
    if (name.contains('Adobo')) return const Color(0xFF388E3C);
    if (name.contains('Lumpia')) return const Color(0xFFE64A19);
    if (name.contains('Rice')) return const Color(0xFF00796B);
    if (name.contains('Sinigang')) return const Color(0xFFF57C00);
    return const Color(0xFFD87D4A);
  }

  Widget _buildDishCard(Dish dish, bool isKitchen) {
    final controller = widget.controller;
    final rimColor = _getDishRimColor(dish.name);
    final hasPhoto = dish.hasPhoto;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isKitchen ? AppColors.kitchenSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
          width: 1.0,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Avatar with Camera Badge, Name, Price, Category, and Switch
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Photo Avatar (Owner can tap to take/change photo)
              GestureDetector(
                onTap: () => _openCamera(context, dish),
                child: SizedBox(
                  width: 58,
                  height: 58,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (hasPhoto)
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFAF5EE),
                            border: Border.all(
                              color: rimColor.withValues(alpha: 0.8),
                              width: 3.0,
                            ),
                          ),
                          padding: const EdgeInsets.all(7),
                          child: (dish.photoUrl ?? dish.image).endsWith('.svg')
                              ? SvgPicture.asset(
                                  dish.photoUrl ?? dish.image,
                                  fit: BoxFit.contain,
                                )
                              : Image.asset(
                                  dish.photoUrl ?? dish.image,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => SvgPicture.asset(
                                    'assets/adobo.svg',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                        )
                      else
                        // No photo state: circular dashed/ring frame with camera icon
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFFF7F2),
                            border: Border.all(
                              color: const Color(0xFFE2B5A0),
                              width: 1.5,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Color(0xFFC23500),
                            size: 22,
                          ),
                        ),

                      // Camera Badge on Photo (Owner Only)
                      if (hasPhoto)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: const Color(0xFFC23500),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.0,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Dish Name & Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dish.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₱ ${dish.price.toStringAsFixed(0)} · ${controller.getCategoryLabel(dish.resolvedCategoryId)}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6F6862),
                      ),
                    ),
                    if (!hasPhoto) ...[
                      const SizedBox(height: 2),
                      GestureDetector(
                        onTap: () => _openCamera(context, dish),
                        child: Text(
                          'Kunan ng litrato',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFC23500),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Availability Switch
              Switch(
                value: dish.isAvailable,
                activeTrackColor: const Color(0xFFC23500),
                activeThumbColor: Colors.white,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFDED6CE),
                onChanged: (_) => controller.toggleDishAvailability(dish.id),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Dashed Divider
          LayoutBuilder(
            builder: (context, constraints) {
              const dashWidth = 4.0;
              const dashSpace = 4.0;
              final dashCount = (constraints.constrainWidth() / (dashWidth + dashSpace)).floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(dashCount, (_) {
                  return SizedBox(
                    width: dashWidth,
                    height: 1.0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: isKitchen ? const Color(0xFF38383C) : const Color(0xFFEDE4DA),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          const SizedBox(height: 14),

          // Bottom Steppers: Stock and Cap
          Row(
            children: [
              // Stock Stepper
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Stock',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6F6862),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildStepperButton(
                        icon: Icons.remove,
                        onPressed: () => controller.updateDishStock(dish.id, dish.stock - 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '${dish.stock}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: dish.stock == 0
                                ? const Color(0xFFC23500)
                                : (isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17)),
                          ),
                        ),
                      ),
                      _buildStepperButton(
                        icon: Icons.add,
                        onPressed: () => controller.updateDishStock(dish.id, dish.stock + 1),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Cap Stepper
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Cap',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6F6862),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildStepperButton(
                        icon: Icons.remove,
                        onPressed: () => controller.updateDishCap(dish.id, dish.cap - 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '${dish.cap}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                          ),
                        ),
                      ),
                      _buildStepperButton(
                        icon: Icons.add,
                        onPressed: () => controller.updateDishCap(dish.id, dish.cap + 1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isKitchen = controller.kitchenMode;
    final allDishes = controller.dishes;
    final visibleDishes = controller.filteredOwnerDishes;
    final categories = controller.foodCategories;
    final activeCategoryId = controller.ownerMenuCategoryId;
    final hasActiveFilter = controller.hasActiveOwnerMenuFilter;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Title Row: Menu Setup, Items Count, and + Magdagdag Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Menu Setup',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${allDishes.length} items',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF75685E),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showAddDishDialog(context),
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC23500),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFC23500).withValues(alpha: 0.32),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add, color: Colors.white, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            'Magdagdag',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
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
          ),

          // Search Bar + Filter Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
            child: Row(
              children: [
                // Rounded Search Capsule
                Expanded(
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: isKitchen ? AppColors.kitchenSurface : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: controller.setOwnerMenuSearchQuery,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Maghanap ng ulam, kanin, inumin',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF8C827A),
                        ),
                        prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF75685E)),
                        suffixIcon: controller.ownerMenuSearchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18, color: Color(0xFF75685E)),
                                onPressed: () {
                                  _searchController.clear();
                                  controller.setOwnerMenuSearchQuery('');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Filter Button with tune icon
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _showFilterSortSheet(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: hasActiveFilter
                            ? const Color(0xFFC23500).withValues(alpha: 0.12)
                            : (isKitchen ? AppColors.kitchenSurface : Colors.white),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: hasActiveFilter
                              ? const Color(0xFFC23500)
                              : (isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA)),
                          width: 1.0,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.tune,
                        color: hasActiveFilter ? const Color(0xFFC23500) : const Color(0xFF1E1A17),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Category Chips: All in one single row at the same height, scrollable sideways
          SizedBox(
            height: 38,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (int index = 0; index < categories.length; index++) ...[
                    if (index > 0) const SizedBox(width: 8),
                    Builder(
                      builder: (context) {
                        final cat = categories[index];
                        final isSelected = activeCategoryId == cat.id;
                        final count = controller.getOwnerDishCountForCategoryId(cat.id);

                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => controller.setOwnerMenuCategoryId(cat.id),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFC23500)
                                    : (isKitchen ? const Color(0xFF262628) : Colors.white),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFC23500)
                                      : (isKitchen ? AppColors.kitchenBorder : const Color(0xFFEDE4DA)),
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.03),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isSelected) ...[
                                    const Icon(Icons.check, size: 15, color: Colors.white),
                                    const SizedBox(width: 5),
                                  ],
                                  Text(
                                    '${cat.name} ($count)',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : (isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Dish Cards List
          Expanded(
            child: visibleDishes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 80,
                            height: 80,
                            child: SvgPicture.asset('assets/rice-cooker.svg'),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Walang nahanap sa ${controller.getCategoryLabel(activeCategoryId)}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            controller.ownerMenuSearchQuery.isNotEmpty || hasActiveFilter
                                ? 'Subukang baguhin ang search o filter sa itaas.'
                                : 'Pindutin ang "Magdagdag" para maglagay ng item.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF75685E)),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: visibleDishes.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final dish = visibleDishes[index];
                      return _buildDishCard(dish, isKitchen);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
