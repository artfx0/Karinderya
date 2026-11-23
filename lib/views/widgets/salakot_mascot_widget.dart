import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SalakotMascotWidget extends StatelessWidget {
  final double mascotSize;
  final bool showBrandTitle;
  final double titleFontSize;

  const SalakotMascotWidget({
    super.key,
    this.mascotSize = 130,
    this.showBrandTitle = true,
    this.titleFontSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Concentric Ripple Ring Container with Mascot Icon
          CustomPaint(
            painter: _ConcentricRipplePainter(),
            child: SizedBox(
              width: mascotSize + 110,
              height: mascotSize + 70,
              child: Center(
                child: SizedBox(
                  width: mascotSize,
                  height: mascotSize,
                  child: Image.asset(
                    'assets/salakot_mascot.png',
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
            ),
          ),
          if (showBrandTitle) ...[
            const SizedBox(height: 4),
            Text(
              'Karinderiya',
              textAlign: TextAlign.center,
              style: GoogleFonts.fredoka(
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConcentricRipplePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 4);

    // 1. Outer subtle concentric ring
    final outerPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, (size.width / 2) - 4, outerPaint);

    // 2. Middle concentric ring
    final middlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawCircle(center, (size.width / 2) - 28, middlePaint);

    // 3. Subtle soft radial glow behind mascot
    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, (size.width / 2) - 42, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
