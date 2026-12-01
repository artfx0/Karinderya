import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Descriptor for a single item in [FloatingPillNavBar].
class FloatingNavItemData {
  final IconData icon;
  final String label;
  final int? badgeCount;

  const FloatingNavItemData({
    required this.icon,
    required this.label,
    this.badgeCount,
  });
}

/// Shared floating pill bottom navigation bar for Owner and Staff dashboards.
///
/// Inactive items render only their icon; the active item smoothly animates
/// open to reveal its text label beside the icon inside a soft pill.
class FloatingPillNavBar extends StatelessWidget {
  final List<FloatingNavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isKitchen;

  const FloatingPillNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.isKitchen,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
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
                    color: Colors.black.withValues(alpha: isKitchen ? 0.35 : 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  for (int i = 0; i < items.length; i++)
                    Expanded(
                      child: _FloatingNavButton(
                        item: items[i],
                        isSelected: currentIndex == i,
                        isKitchen: isKitchen,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingNavButton extends StatelessWidget {
  final FloatingNavItemData item;
  final bool isSelected;
  final bool isKitchen;
  final VoidCallback onTap;

  const _FloatingNavButton({
    required this.item,
    required this.isSelected,
    required this.isKitchen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFFC23500);
    final inactiveColor = isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E);
    final activeBg = isKitchen ? const Color(0xFF2E2E32) : const Color(0xFFFFF0E8);

    return Semantics(
      label: item.label,
      button: true,
      selected: isSelected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: isSelected ? activeBg : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      AnimatedScale(
                        scale: isSelected ? 1.05 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        child: Icon(
                          item.icon,
                          color: isSelected ? activeColor : inactiveColor,
                          size: 21,
                        ),
                      ),
                      if (item.badgeCount != null && item.badgeCount! > 0)
                        Positioned(
                          right: -7,
                          top: -5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD32F2F),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
                                width: 1.5,
                              ),
                            ),
                            constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                            child: Text(
                              '${item.badgeCount}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: isSelected
                        ? Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9.5,
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                                color: activeColor,
                              ),
                            ),
                          )
                        : Opacity(
                            opacity: 0.0,
                            child: SizedBox(
                              width: 0,
                              height: 0,
                              child: Text(item.label),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
