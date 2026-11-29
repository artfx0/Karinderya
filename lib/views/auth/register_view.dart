import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/karinderya_controller.dart';
import '../../models/app_state.dart';
import '../../services/smtp_service.dart';
import '../../theme/app_theme.dart';

class RegisterView extends StatefulWidget {
  final KarinderyaController controller;

  const RegisterView({super.key, required this.controller});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _selectedGender = 'Male';
  bool _passwordVisible = false;
  bool _isSubmitting = false;

  String? _firstNameError;
  String? _lastNameError;
  String? _emailError;
  String? _passwordError;
  String? _formError;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _firstNameError = first.isEmpty ? 'Please enter your first name.' : null;
      _lastNameError = last.isEmpty ? 'Please enter your last name.' : null;
      _emailError = email.isEmpty || !email.contains('@')
          ? 'Please enter a valid email address.'
          : null;
      _passwordError = password.length < 8
          ? 'Password must be at least 8 characters.'
          : null;
      _formError = null;
    });

    if (_firstNameError != null ||
        _lastNameError != null ||
        _emailError != null ||
        _passwordError != null) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final result = await widget.controller.registerStaff(
        firstName: first,
        lastName: last,
        gender: _selectedGender,
        email: email,
        password: password,
      );

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      if (result.success) {
        _showSuccessDialog(email, '$first $last');
      } else {
        setState(() {
          _formError = result.message;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _formError = 'Failed to submit registration: $e';
      });
    } finally {
      if (mounted && _isSubmitting) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSuccessDialog(String email, String fullName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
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
                const SizedBox(height: 18),
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mark_email_read_rounded,
                    color: Color(0xFF2E7D32),
                    size: 32,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Approval Request Dispatched!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E1A17),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Salamat, $fullName! Your staff registration was submitted. An approval email has been dispatched via SMTP to store owner Aling Nena. Once accepted, you can immediately sign in.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6F6862),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),

                // Button 1: Redirect to Gmail Inbox (Functional)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC03200),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      await SmtpService.instance.openGmailInbox();
                    },
                    icon: const Icon(Icons.mail_outline_rounded, size: 20),
                    label: Text(
                      'Open Gmail Inbox',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Button 2: Proceed to Sign in
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color(0xFFC03200),
                        width: 1.3,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      widget.controller.setScreen(ScreenState.login);
                    },
                    child: Text(
                      'Go to Sign in',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFC03200),
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
        final bottomPadding = MediaQuery.of(context).padding.bottom;
        final isKitchen = widget.controller.kitchenMode;
        final scaffoldBg = isKitchen ? const Color(0xFF141416) : const Color(0xFFFFF6EC);

        return Scaffold(
          backgroundColor: scaffoldBg,
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Top Orange Gradient Header (Pinned to top at y=0)
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: isKitchen
                                    ? null
                                    : const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        stops: [0.0, 0.45, 0.80, 1.0],
                                        colors: [
                                          Color(0xFFDC3800),
                                          Color(0xFFE3541D),
                                          Color(0xFFE97849),
                                          Color(0xFFF0B492),
                                        ],
                                      ),
                                color: isKitchen ? const Color(0xFF1E1E20) : null,
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(24),
                                ),
                              ),
                              padding: EdgeInsets.fromLTRB(
                                16,
                                topPadding > 0 ? topPadding + 8 : 16,
                                16,
                                24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Back Button in circular translucent container
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () {
                                        widget.controller.setScreen(ScreenState.splash);
                                      },
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.22),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.chevron_left_rounded,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),

                                  // Title: "Create your account" (ExtraBold 800)
                                  Text(
                                    'Create your account',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 27,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),

                                  // Subtitle: "Set up your store in a minute." (Medium 500)
                                  Text(
                                    'Set up your store in a minute.',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white.withValues(alpha: 0.95),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // 2. Form Body on Cream Background
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_formError != null) ...[
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.chiliRed.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(12),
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
                                              _formError!,
                                              style: GoogleFonts.plusJakartaSans(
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

                                  // First Name & Last Name (Separated into two fields)
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'First name',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: isKitchen
                                                    ? Colors.white
                                                    : const Color(0xFF1E1A17),
                                              ),
                                            ),
                                            const SizedBox(height: 7),
                                            TextField(
                                              controller: _firstNameController,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w500,
                                                color: isKitchen
                                                    ? Colors.white
                                                    : const Color(0xFF1E1A17),
                                              ),
                                              decoration: _buildInputDecoration(
                                                hint: 'Juan',
                                                isKitchen: isKitchen,
                                                hasError: _firstNameError != null,
                                              ),
                                            ),
                                            if (_firstNameError != null) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                _firstNameError!,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.chiliRed,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Last name',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: isKitchen
                                                    ? Colors.white
                                                    : const Color(0xFF1E1A17),
                                              ),
                                            ),
                                            const SizedBox(height: 7),
                                            TextField(
                                              controller: _lastNameController,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 14.5,
                                                fontWeight: FontWeight.w500,
                                                color: isKitchen
                                                    ? Colors.white
                                                    : const Color(0xFF1E1A17),
                                              ),
                                              decoration: _buildInputDecoration(
                                                hint: 'Dela Cruz',
                                                isKitchen: isKitchen,
                                                hasError: _lastNameError != null,
                                              ),
                                            ),
                                            if (_lastNameError != null) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                _lastNameError!,
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.chiliRed,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),

                                  // Gender Selection
                                  Text(
                                    'Gender',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: isKitchen
                                          ? Colors.white
                                          : const Color(0xFF1E1A17),
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  DropdownButtonFormField<String>(
                                    initialValue: _selectedGender,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                      color: isKitchen
                                          ? Colors.white
                                          : const Color(0xFF1E1A17),
                                    ),
                                    dropdownColor: isKitchen
                                        ? const Color(0xFF242426)
                                        : Colors.white,
                                    decoration: _buildInputDecoration(
                                      hint: 'Select gender',
                                      isKitchen: isKitchen,
                                      hasError: false,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'Male',
                                        child: Text('Male'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Female',
                                        child: Text('Female'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Prefer not to say',
                                        child: Text('Prefer not to say'),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _selectedGender = val;
                                        });
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 14),

                                  // Email or phone
                                  Text(
                                    'Email or phone',
                                    style: GoogleFonts.plusJakartaSans(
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
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                      color: isKitchen
                                          ? Colors.white
                                          : const Color(0xFF1E1A17),
                                    ),
                                    decoration: _buildInputDecoration(
                                      hint: 'name@store.com',
                                      isKitchen: isKitchen,
                                      hasError: _emailError != null,
                                    ),
                                  ),
                                  if (_emailError != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _emailError!,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.chiliRed,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 14),

                                  // Password
                                  Text(
                                    'Password',
                                    style: GoogleFonts.plusJakartaSans(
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
                                    obscureText: !_passwordVisible,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                      color: isKitchen
                                          ? Colors.white
                                          : const Color(0xFF1E1A17),
                                    ),
                                    decoration: _buildInputDecoration(
                                      hint: 'At least 8 characters',
                                      isKitchen: isKitchen,
                                      hasError: _passwordError != null,
                                    ).copyWith(
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _passwordVisible
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: isKitchen
                                              ? const Color(0xFFA8A29E)
                                              : const Color(0xFF75685E),
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _passwordVisible = !_passwordVisible;
                                          });
                                        },
                                        tooltip: _passwordVisible
                                            ? 'Hide password'
                                            : 'Show password',
                                      ),
                                    ),
                                  ),
                                  if (_passwordError != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _passwordError!,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.chiliRed,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 22),

                                  // Primary Button: "Create account"
                                  SizedBox(
                                    height: 50,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFC03200),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: _isSubmitting ? null : _handleRegister,
                                      child: _isSubmitting
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : Text(
                                              'Create account',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Flexible Spacer to push footer to bottom on tall screens
                            const Spacer(),

                            // 3. Bottom Footer: "Already have an account? Sign in"
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                20,
                                20,
                                20,
                                bottomPadding > 0 ? bottomPadding + 16 : 28,
                              ),
                              child: Center(
                                child: GestureDetector(
                                  onTap: () {
                                    widget.controller.setScreen(ScreenState.login);
                                  },
                                  child: Text.rich(
                                    TextSpan(
                                      text: 'Already have an account? ',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: isKitchen
                                            ? const Color(0xFFA8A29E)
                                            : const Color(0xFF75685E),
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'Sign in',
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
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required bool isKitchen,
    required bool hasError,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.plusJakartaSans(
        fontSize: 14.5,
        color: isKitchen ? const Color(0xFF757575) : const Color(0xFF9E9E9E),
      ),
      filled: true,
      fillColor: isKitchen ? const Color(0xFF242426) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: hasError
              ? AppColors.chiliRed
              : (isKitchen ? const Color(0xFF38383C) : const Color(0xFFE5DCD2)),
          width: 1.2,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: hasError
              ? AppColors.chiliRed
              : (isKitchen ? const Color(0xFF38383C) : const Color(0xFFE5DCD2)),
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: hasError ? AppColors.chiliRed : const Color(0xFFC03200),
          width: 1.8,
        ),
      ),
    );
  }
}
