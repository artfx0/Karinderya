import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../models/staff_member.dart';
import '../../services/smtp_service.dart';
import '../../theme/app_theme.dart';

class StaffTabView extends StatefulWidget {
  final KarinderyaController controller;

  const StaffTabView({super.key, required this.controller});

  @override
  State<StaffTabView> createState() => _StaffTabViewState();
}

class _StaffTabViewState extends State<StaffTabView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.controller.ownerStaffSearchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddStaffSheet(BuildContext context) {
    final controller = widget.controller;
    final nameController = TextEditingController();
    UserRole selectedRole = UserRole.staff;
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
              color: controller.kitchenMode ? const Color(0xFF1E1E20) : AppColors.paperCard,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(
                color: controller.kitchenMode ? const Color(0xFF2E2E32) : AppColors.line,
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
                      color: AppColors.line,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Magdagdag ng Kawani (Add Staff)',
                  style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),

                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Buong Pangalan (Full Name)',
                    filled: true,
                    fillColor: AppColors.warmCream,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<UserRole>(
                  initialValue: selectedRole,
                  decoration: InputDecoration(
                    labelText: 'Tungkulin (Role)',
                    filled: true,
                    fillColor: AppColors.warmCream,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: const [
                    DropdownMenuItem(value: UserRole.staff, child: Text('Staff Cashier')),
                    DropdownMenuItem(value: UserRole.owner, child: Text('May-ari (Owner)')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setSheetState(() => selectedRole = val);
                    }
                  },
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: GoogleFonts.plusJakartaSans(color: AppColors.chiliRed, fontSize: 12)),
                ],
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isEmpty) {
                        setSheetState(() => error = 'Paki-lagay po ang buong pangalan.');
                        return;
                      }

                      controller.addStaff(
                        StaffMember(
                          id: 'staff-${DateTime.now().millisecondsSinceEpoch}',
                          name: name,
                          role: selectedRole,
                          onShift: true,
                        ),
                      );

                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$name naidagdag sa listahan ng kawani!'),
                          backgroundColor: AppColors.leafGreen,
                        ),
                      );
                    },
                    child: const Text('I-save ang Kawani'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isKitchen = controller.kitchenMode;
    final staffList = controller.filteredStaff;
    final pendingList = controller.pendingRegistrations;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Header Row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Mga Kawani (${staffList.length})',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isKitchen ? AppColors.kitchenText : AppColors.darkBrown,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.person_add, size: 18),
                  label: const Text('Add Staff'),
                  onPressed: () => _showAddStaffSheet(context),
                ),
              ],
            ),
          ),

          // Real-Time Employee Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: controller.setOwnerStaffSearchQuery,
              decoration: InputDecoration(
                hintText: 'Maghanap ng pangalan ng kawani...',
                prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.mutedBrown),
                suffixIcon: controller.ownerStaffSearchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          controller.setOwnerStaffSearchQuery('');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                filled: true,
                fillColor: isKitchen ? AppColors.kitchenSurface : AppColors.paperCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isKitchen ? AppColors.kitchenBorder : AppColors.line,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isKitchen ? AppColors.kitchenBorder : AppColors.line,
                    width: isKitchen ? 2 : 1,
                  ),
                ),
              ),
            ),
          ),

          // Staff Registrations Section (Pending Approvals & SMTP Confirmation)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: pendingList.isNotEmpty
                    ? (isKitchen ? const Color(0xFF261D1A) : const Color(0xFFFFF1EB))
                    : (isKitchen ? AppColors.kitchenSurface : Colors.white),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: pendingList.isNotEmpty
                      ? const Color(0xFFC03200).withValues(alpha: 0.35)
                      : const Color(0xFFEDE4DA),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: pendingList.isNotEmpty
                                    ? const Color(0xFFC03200)
                                    : const Color(0xFF1B7F39),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${pendingList.length}',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                pendingList.isNotEmpty
                                    ? 'Pending Staff Approvals'
                                    : 'Staff Registrations',
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: pendingList.isNotEmpty
                                      ? (isKitchen ? Colors.white : const Color(0xFF902600))
                                      : (isKitchen ? Colors.white : const Color(0xFF1E1A17)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.mark_email_read_outlined, size: 14, color: Color(0xFFC03200)),
                            const SizedBox(width: 4),
                            Text(
                              'SMTP Active',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFC03200),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (pendingList.isEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Lahat ng rehistro ng kawani ay beripikado. Ang mga bagong aplikasyon mula sa Create Account ay lalabas dito upang kumpirmahin bago sila makapag-login gamit ang SMTP notification.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF75685E),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    ...pendingList.map((reg) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isKitchen ? const Color(0xFF333336) : const Color(0xFFF0E0D6),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: const Color(0xFFC03200).withValues(alpha: 0.15),
                                  child: Text(
                                    reg.firstName.isNotEmpty ? reg.firstName[0].toUpperCase() : 'S',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: const Color(0xFFC03200),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        reg.fullName,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      Text(
                                        '${reg.gender} • ${reg.email}',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          color: isKitchen ? const Color(0xFFA8A29E) : const Color(0xFF75685E),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.chiliRed,
                                      side: const BorderSide(color: AppColors.chiliRed),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                    ),
                                    onPressed: () {
                                      controller.rejectStaffRegistration(reg.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Tinanggihan ang aplikasyon ni ${reg.fullName}.'),
                                          backgroundColor: AppColors.chiliRed,
                                        ),
                                      );
                                    },
                                    child: const Text('Decline'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    icon: const Icon(Icons.check_circle_rounded, size: 16),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1B7F39),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                    ),
                                    onPressed: () async {
                                      await controller.approveStaffRegistration(reg.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Naaprubahan si ${reg.fullName}! Naipadala ang SMTP confirmation email kay ${reg.email}.',
                                              style: GoogleFonts.plusJakartaSans(fontSize: 12.5),
                                            ),
                                            backgroundColor: const Color(0xFF1B7F39),
                                            duration: const Duration(seconds: 4),
                                            action: SnackBarAction(
                                              label: 'Open Gmail',
                                              textColor: Colors.white,
                                              onPressed: () => SmtpService.instance.openGmailInbox(),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    label: const Text('Confirm'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),

          // Staff Cards List
          Expanded(
            child: staffList.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.person_search, size: 52, color: AppColors.mutedBrown),
                          const SizedBox(height: 10),
                          Text(
                            'Walang kawaning nahanap',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isKitchen ? AppColors.kitchenText : AppColors.darkBrown,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Subukang maglagay ng ibang pangalan sa search bar.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedBrown),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: staffList.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final member = staffList[index];

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isKitchen ? AppColors.kitchenSurface : AppColors.paperCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isKitchen ? AppColors.kitchenBorder : AppColors.line,
                      width: isKitchen ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: member.role == UserRole.owner
                            ? AppColors.brandOrange.withValues(alpha: 0.15)
                            : AppColors.primary.withValues(alpha: 0.15),
                        child: Text(
                          member.avatarInitials,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: member.role == UserRole.owner ? AppColors.brandOrange : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isKitchen ? AppColors.kitchenText : AppColors.darkBrown,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: member.role == UserRole.owner
                                    ? AppColors.brandOrange.withValues(alpha: 0.1)
                                    : AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                member.role == UserRole.owner ? 'MAY-ARI (OWNER)' : 'STAFF CASHIER',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: member.role == UserRole.owner ? AppColors.brandOrange : AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: member.onShift
                                  ? AppColors.leafGreen.withValues(alpha: 0.12)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              member.onShift ? 'On shift' : 'Off shift',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: member.onShift ? AppColors.leafGreen : Colors.grey.shade600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Switch(
                            value: member.onShift,
                            activeTrackColor: AppColors.leafGreen,
                            onChanged: (_) => controller.toggleStaffShift(member.id),
                          ),
                        ],
                      ),
                    ],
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
