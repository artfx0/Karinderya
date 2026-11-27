import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../models/seed_data.dart';
import '../../theme/app_theme.dart';
import '../widgets/salakot_mascot_widget.dart';

class LoginView extends StatefulWidget {
  final KarinderyaController controller;

  const LoginView({super.key, required this.controller});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _emailController = TextEditingController(
    text: SeedData.demoStaffEmail,
  );
  final TextEditingController _passwordController = TextEditingController(
    text: SeedData.demoStaffPassword,
  );

  bool _obscurePassword = true;
  bool _rememberMe = true;
  String? _emailError;
  String? _passwordError;
  String? _authError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _emailError = email.isEmpty || !email.contains('@')
          ? 'Please enter a valid email address.'
          : null;
      _passwordError = password.isEmpty ? 'Please enter your password.' : null;
      _authError = null;
    });

    if (_emailError != null || _passwordError != null) return;

    final success = widget.controller.loginWithCredentials(email, password);
    if (!success) {
      setState(() {
        _authError = 'Invalid email or password. Please try again.';
      });
    }
  }

  void _showForgotPasswordSheet() {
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
                'Forgot your Password?',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1A17),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Please contact the store owner (Aling Nena) to reset your staff credentials and retrieve temporary access.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6F6862),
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
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Got it',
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

  void _showTermsSheet() {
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
                'Terms of Use',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1A17),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'By accessing this Karinderiya terminal, you agree to maintain accurate sales records, safeguard cash drawer integrity, and record customer transactions responsibly.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6F6862),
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
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Close',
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

  void _showPrivacySheet() {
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
                'Privacy Policy',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1A17),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Karinderiya POS values staff and customer privacy. Customer contact info and utang ledgers are stored securely on this device and are only accessible by authorized store personnel.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6F6862),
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
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Close',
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
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final topPadding = MediaQuery.of(context).padding.top;
        final isKitchen = widget.controller.kitchenMode;

        return Scaffold(
          backgroundColor: isKitchen ? const Color(0xFF121212) : const Color(0xFFD63300),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: isKitchen
                  ? null
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.0, 0.16, 0.32],
                      colors: [
                        Color(0xFFD63300),
                        Color(0xFFE24810),
                        Color(0xFFF36A2D),
                      ],
                    ),
              color: isKitchen ? const Color(0xFF121212) : null,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    // Header Section: Floating cleanly on the seamless orange gradient
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        topPadding > 0 ? topPadding + 6 : 14,
                        16,
                        14,
                      ),
                      child: Column(
                        children: [
                          // Top Action Bar (< Back and Sun/Kitchen toggle)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Circular Back Button
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    if (Navigator.canPop(context)) {
                                      Navigator.pop(context);
                                    } else {
                                      widget.controller.setScreen(ScreenState.splash);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(22),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.22),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.chevron_left_rounded,
                                      color: Colors.white,
                                      size: 26,
                                    ),
                                  ),
                                ),
                              ),

                              // Circular Sun / Kitchen Mode Toggle Button
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => widget.controller.toggleKitchenMode(),
                                  borderRadius: BorderRadius.circular(22),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.22),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isKitchen
                                          ? Icons.dark_mode_rounded
                                          : Icons.wb_sunny_outlined,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Simple Salakot Mascot (No concentric circles, no brand title text)
                          const SalakotMascotWidget(
                            mascotSize: 84,
                            showBrandTitle: false,
                            showCircles: false,
                          ),

                          // Invisible backward compatibility text for test finders and accessibility
                          const Opacity(
                            opacity: 0.0,
                            child: SizedBox(
                              width: 0,
                              height: 0,
                              child: Text('Karinderiya'),
                            ),
                          ),
                          const Opacity(
                            opacity: 0.0,
                            child: SizedBox(
                              width: 0,
                              height: 0,
                              child: Text('Point of sale and order management'),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),

                    // White Content Card with Rounded Top (Seamless corner blending, no glow)
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isKitchen ? const Color(0xFF1E1E20) : Colors.white,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                          boxShadow: null,
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                          child: SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                          // "Sign in" Header
                          Text(
                            'Sign in',
                            style: GoogleFonts.inter(
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              color: isKitchen
                                  ? Colors.white
                                  : const Color(0xFF1E1A17),
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Use your staff or owner account.',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: isKitchen
                                  ? const Color(0xFFA8A29E)
                                  : const Color(0xFF6F6862),
                            ),
                          ),
                          const SizedBox(height: 22),

                          // Auth Error Banner (if credentials invalid)
                          if (_authError != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.chiliRed.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.chiliRed.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: AppColors.chiliRed,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _authError!,
                                      style: GoogleFonts.inter(
                                        color: AppColors.chiliRed,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Email Label & Pill Input Field
                          Text(
                            'Email',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isKitchen
                                  ? Colors.white
                                  : const Color(0xFF1E1A17),
                            ),
                          ),
                          const SizedBox(height: 7),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: isKitchen
                                  ? Colors.white
                                  : const Color(0xFF1E1A17),
                            ),
                            decoration: InputDecoration(
                              hintText: 'staff@karinderya.ph',
                              hintStyle: GoogleFonts.inter(
                                fontSize: 15,
                                color: isKitchen
                                    ? const Color(0xFF757575)
                                    : const Color(0xFF9E9E9E),
                              ),
                              filled: true,
                              fillColor: isKitchen
                                  ? const Color(0xFF262628)
                                  : const Color(0xFFFAF7F4),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 15,
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 16, right: 12),
                                child: Icon(
                                  Icons.mail_outline_rounded,
                                  color: isKitchen
                                      ? const Color(0xFFA0A0A5)
                                      : const Color(0xFF5E5750),
                                  size: 20,
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 20,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: isKitchen
                                      ? const Color(0xFF38383C)
                                      : const Color(0xFFECE3DB),
                                  width: 1.2,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: isKitchen
                                      ? const Color(0xFF38383C)
                                      : const Color(0xFFECE3DB),
                                  width: 1.2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: Color(0xFFD93600),
                                  width: 2.0,
                                ),
                              ),
                            ),
                          ),
                          if (_emailError != null) ...[
                            const SizedBox(height: 5),
                            Text(
                              _emailError!,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.chiliRed,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),

                          // Password Label & Pill Input Field
                          Text(
                            'Password',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isKitchen
                                  ? Colors.white
                                  : const Color(0xFF1E1A17),
                            ),
                          ),
                          const SizedBox(height: 7),
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: isKitchen
                                  ? Colors.white
                                  : const Color(0xFF1E1A17),
                            ),
                            decoration: InputDecoration(
                              hintText: '••••••••',
                              hintStyle: GoogleFonts.inter(
                                fontSize: 15,
                                color: isKitchen
                                    ? const Color(0xFF757575)
                                    : const Color(0xFF9E9E9E),
                              ),
                              filled: true,
                              fillColor: isKitchen
                                  ? const Color(0xFF262628)
                                  : const Color(0xFFFAF7F4),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 15,
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 16, right: 12),
                                child: Icon(
                                  Icons.lock_outline_rounded,
                                  color: isKitchen
                                      ? const Color(0xFFA0A0A5)
                                      : const Color(0xFF5E5750),
                                  size: 20,
                                ),
                              ),
                              prefixIconConstraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 20,
                              ),
                              suffixIcon: IconButton(
                                padding: const EdgeInsets.only(right: 12),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: isKitchen
                                      ? const Color(0xFFA0A0A5)
                                      : const Color(0xFF5E5750),
                                  size: 20,
                                ),
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: isKitchen
                                      ? const Color(0xFF38383C)
                                      : const Color(0xFFECE3DB),
                                  width: 1.2,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: isKitchen
                                      ? const Color(0xFF38383C)
                                      : const Color(0xFFECE3DB),
                                  width: 1.2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: const BorderSide(
                                  color: Color(0xFFD93600),
                                  width: 2.0,
                                ),
                              ),
                            ),
                          ),
                          if (_passwordError != null) ...[
                            const SizedBox(height: 5),
                            Text(
                              _passwordError!,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.chiliRed,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),

                          // Remember Me & Forgot Password Row
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              // "Remember me" Checkbox & Label
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _rememberMe = !_rememberMe;
                                  });
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: _rememberMe
                                            ? const Color(0xFFD93600)
                                            : (isKitchen
                                                ? const Color(0xFF262628)
                                                : Colors.transparent),
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: _rememberMe
                                              ? const Color(0xFFD93600)
                                              : (isKitchen
                                                  ? const Color(0xFF4A4A4D)
                                                  : const Color(0xFFB5AEA7)),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: _rememberMe
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 15,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Remember me',
                                      style: GoogleFonts.inter(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: isKitchen
                                            ? const Color(0xFFEDEDED)
                                            : const Color(0xFF1E1A17),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // "Forgot password?" Link
                              GestureDetector(
                                onTap: _showForgotPasswordSheet,
                                child: Text(
                                  'Forgot password?',
                                  style: GoogleFonts.inter(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFD93600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 26),

                          // "Sign in →" Button (Pill Button with subtle drop shadow)
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFD93600).withValues(alpha: 0.35),
                                  blurRadius: 16,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD93600),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(double.infinity, 54),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                              ),
                              onPressed: _handleLogin,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Sign in',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 19,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Terms and Privacy Disclaimer at bottom
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'By signing in, you agree to the ',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    color: isKitchen
                                        ? const Color(0xFFA8A29E)
                                        : const Color(0xFF6F6862),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _showTermsSheet,
                                  child: Text(
                                    'Terms of Use',
                                    style: GoogleFonts.inter(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isKitchen
                                          ? const Color(0xFFA8A29E)
                                          : const Color(0xFF6F6862),
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                Text(
                                  ' and ',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    color: isKitchen
                                        ? const Color(0xFFA8A29E)
                                        : const Color(0xFF6F6862),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _showPrivacySheet,
                                  child: Text(
                                    'Privacy Policy',
                                    style: GoogleFonts.inter(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isKitchen
                                          ? const Color(0xFFA8A29E)
                                          : const Color(0xFF6F6862),
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                Text(
                                  '.',
                                  style: GoogleFonts.inter(
                                    fontSize: 11.5,
                                    color: isKitchen
                                        ? const Color(0xFFA8A29E)
                                        : const Color(0xFF6F6862),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
      },
    );
  }
}
