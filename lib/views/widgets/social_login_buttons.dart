import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class SocialLoginRow extends StatelessWidget {
  final VoidCallback onFacebookTap;
  final VoidCallback onGoogleTap;
  final VoidCallback onAppleTap;

  const SocialLoginRow({
    super.key,
    required this.onFacebookTap,
    required this.onGoogleTap,
    required this.onAppleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSocialCircle(
          backgroundColor: const Color(0xFF4267B2), // Facebook Blue
          onTap: onFacebookTap,
          tooltip: 'Continue with Facebook',
          child: Text(
            'f',
            style: GoogleFonts.roboto(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 20),
        _buildSocialCircle(
          backgroundColor: const Color(0xFF4285F4), // Google Blue as in Reference
          onTap: onGoogleTap,
          tooltip: 'Continue with Google',
          child: Text(
            'G',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 20),
        _buildSocialCircle(
          backgroundColor: Colors.black, // Apple Black
          onTap: onAppleTap,
          tooltip: 'Continue with Apple',
          child: const _AppleLogoWidget(size: 20, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildSocialCircle({
    required Color backgroundColor,
    required VoidCallback onTap,
    required String tooltip,
    required Widget child,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _AppleLogoWidget extends StatelessWidget {
  final double size;
  final Color color;

  const _AppleLogoWidget({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    // Vector silhouette of Apple logo
    return SizedBox(
      width: size,
      height: size,
      child: SvgPicture.string(
        '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 170 170" fill="$_hexColor">
          <path d="M150.37 130.25c-2.45 5.66-5.35 10.87-8.71 15.66-4.58 6.53-8.33 11.05-11.22 13.56-4.48 4.12-9.28 6.23-14.42 6.35-3.69 0-8.14-1.05-13.32-3.18-5.19-2.12-9.97-3.17-14.34-3.17-4.58 0-9.49 1.05-14.75 3.17-5.26 2.13-9.5 3.24-12.74 3.35-4.35.13-9.16-1.9-14.42-6.08-3.7-3.04-7.58-7.75-11.64-14.14-5.43-8.5-9.69-18.02-12.78-28.56-3.08-10.53-4.63-20.73-4.63-30.59 0-15.02 3.86-27.18 11.58-36.48 7.72-9.3 17.29-14.07 28.72-14.31 4.57 0 9.87 1.25 15.91 3.75 6.04 2.5 10.02 3.8 11.95 3.91 1.93-.11 6.13-1.46 12.6-4.06 6.47-2.6 11.83-3.78 16.08-3.53 12.44.68 22.37 5.16 29.8 13.43-10.8 6.53-16.07 15.66-15.82 27.39.26 9.17 3.76 16.89 10.51 23.16 6.75 6.28 14.86 9.87 24.33 10.79-2.2 6.64-4.87 13.26-8.01 19.86zM119.22 31.84c0-7.29 2.65-14.05 7.95-20.29 5.3-6.24 11.8-10.14 19.51-11.71.69 2.69 1.04 5.39 1.04 8.1 0 7.37-2.82 14.36-8.46 20.97-5.64 6.6-12.3 10.42-19.98 11.45-.06-2.86-.06-5.71-.06-8.52z"/>
        </svg>''',
        fit: BoxFit.contain,
      ),
    );
  }

  String get _hexColor {
    return '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  }
}
