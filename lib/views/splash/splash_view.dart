import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../widgets/salakot_mascot_widget.dart';

class SplashView extends StatelessWidget {
  final KarinderyaController controller;

  const SplashView({super.key, required this.controller});

  void _showSignUpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Need an Account?',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Staff accounts are registered directly by the store owner through the Owner Staff Management dashboard.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6E6E73),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD93600),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Understood',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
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
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.40, 0.65, 0.85, 1.0],
            colors: [
              Color(0xFFD63300), // Vibrant rich orange at the top
              Color(0xFFE24810),
              Color(0xFFFA9056), // Warm peach blend
              Color(0xFFFDEEE0), // Soft cream transition
              Color(0xFFFAF6F0), // Clean ivory/cream bottom
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    SizedBox(height: topPadding > 0 ? 12 : 24),
                    const Spacer(flex: 3),

                    // Salakot Mascot & Concentric Ripple Circles & Brand Title
                    const SalakotMascotWidget(
                      mascotSize: 130,
                      showBrandTitle: true,
                      titleFontSize: 42,
                    ),

                    const Spacer(flex: 4),

                    // Subtitle: "Orders, payments, and daily sales in one place."
                    Text(
                      'Orders, payments, and daily sales in one place.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6E5D50),
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Primary Button: "Sign in"
                    SizedBox(
                      height: 54,
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD93600),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(27),
                          ),
                          shadowColor: const Color(0xFFD93600).withValues(alpha: 0.35),
                        ),
                        onPressed: () {
                          controller.setScreen(ScreenState.login);
                        },
                        child: Text(
                          'Sign in',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Secondary Button: "Create an account"
                    SizedBox(
                      height: 54,
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: const Color(0xFFFAF6F0).withValues(alpha: 0.85),
                          side: const BorderSide(
                            color: Color(0xFFD93600),
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(27),
                          ),
                        ),
                        onPressed: () => _showSignUpSheet(context),
                        child: Text(
                          'Create an account',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFD93600),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: bottomPadding > 0 ? bottomPadding + 8 : 28),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
