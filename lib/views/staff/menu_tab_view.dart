import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../theme/app_theme.dart';
import '../widgets/dish_card.dart';

class MenuTabView extends StatefulWidget {
  final KarinderyaController controller;

  const MenuTabView({super.key, required this.controller});

  @override
  State<MenuTabView> createState() => _MenuTabViewState();
}

class _MenuTabViewState extends State<MenuTabView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.controller.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    // Simulate refreshing menu data
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() {});
    }
  }

  String _getCategoryTitle(DishCategory category) {
    switch (category) {
      case DishCategory.all:
        return 'All';
      case DishCategory.ulam:
        return 'Ulam';
      case DishCategory.rice:
        return 'Rice';
      case DishCategory.soup:
        return 'Soup';
      case DishCategory.drinks:
        return 'Drink';
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isKitchen = controller.kitchenMode;
    final dishes = controller.filteredDishes;

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: AppColors.primary,
      child: CustomScrollView(
        slivers: [
          // Search & Filter Header matching Reference Image 3
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Full Pill Search Bar: "Search ulam, kanin, or inumin..."
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => controller.setSearchQuery(val),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search ulam, kanin, or inumin...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        color: isKitchen ? const Color(0xFF757575) : const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w400,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 14, right: 10),
                        child: Icon(
                          Icons.search_rounded,
                          color: isKitchen ? const Color(0xFFA0A0A5) : const Color(0xFF64748B),
                          size: 22,
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 22,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: isKitchen ? const Color(0xFFA0A0A5) : const Color(0xFF64748B)),
                              onPressed: () {
                                _searchController.clear();
                                controller.setSearchQuery('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide(
                          color: isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFE2E8F0),
                          width: 1.2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide(
                          color: isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFE2E8F0),
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: const BorderSide(
                          color: Color(0xFFD93600),
                          width: 1.8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Horizontal Scrolling Category Filter Pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final catEntry in [
                          (id: 'all', label: _getCategoryTitle(DishCategory.all)),
                          for (final c in controller.foodCategories) (id: c.id, label: c.name),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(catEntry.label),
                              showCheckmark: false,
                              selected: controller.selectedCategoryId == catEntry.id,
                              onSelected: (_) => controller.setSelectedCategoryId(catEntry.id),
                              backgroundColor: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
                              selectedColor: const Color(0xFFD93600),
                              labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                              labelStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: controller.selectedCategoryId == catEntry.id
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                color: controller.selectedCategoryId == catEntry.id
                                    ? Colors.white
                                    : (isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17)),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                                side: controller.selectedCategoryId == catEntry.id
                                    ? BorderSide.none
                                    : BorderSide(
                                        color: isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFE2E8F0),
                                        width: 1.2,
                                      ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // "Today's Menu" Title & "6 dishes" Count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Today's Menu",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isKitchen ? AppColors.kitchenText : const Color(0xFF1E1A17),
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        '${dishes.length} ${dishes.length == 1 ? "dish" : "dishes"}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Dishes Grid or Empty State
          if (dishes.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: SvgPicture.asset(
                          controller.searchQuery.isNotEmpty ? 'assets/empty-pot.svg' : 'assets/rice-cooker.svg',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.searchQuery.isNotEmpty
                            ? 'Wala po kaming nahanap.'
                            : 'Wala pang menu ngayon.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBrown,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.searchQuery.isNotEmpty
                            ? 'Subukang mag-search ng ibang pangalan ng ulam.'
                            : 'Magdagdag ng mga ulam mula sa Menu Setup.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          color: AppColors.mutedBrown,
                        ),
                      ),
                      if (controller.searchQuery.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        OutlinedButton(
                          onPressed: () {
                            _searchController.clear();
                            controller.setSearchQuery('');
                          },
                          child: const Text('I-clear ang Search'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100), // bottom clearance for floating cart
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.crossAxisExtent > 700 ? 4 : 2;
                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.66,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final dish = dishes[index];
                        return DishCard(
                          dish: dish,
                          controller: controller,
                        );
                      },
                      childCount: dishes.length,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
