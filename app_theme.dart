import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF0D47A1);
  static const Color darkBlue = Color(0xFF072A63);
  static const Color lightBlue = Color(0xFFE3F2FD);
  static const Color accentBlue = Color(0xFF1976D2);
  static const Color warmGold = Color(0xFFF59E0B);
  static const Color successGreen = Color(0xFF15803D);
  static const Color dangerRed = Color(0xFFB91C1C);
  static const Color scaffoldBg = Color(0xFFF4F7FB);
  static const Color cardWhite = Colors.white;
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
}

class AppTheme {
  static ThemeData get blueTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primaryBlue,
      scaffoldBackgroundColor: AppColors.scaffoldBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryBlue,
        primary: AppColors.primaryBlue,
        secondary: AppColors.accentBlue,
        surface: AppColors.cardWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class UpperEgyptMascot extends StatelessWidget {
  final double size;
  final String? badgeText;

  const UpperEgyptMascot({
    super.key,
    this.size = 72,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _SaeediCharacterPainter(),
          ),
        ),
        if (badgeText != null && badgeText!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.accentBlue.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              badgeText!,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: AppColors.darkBlue,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SaeediCharacterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.5);

    canvas.drawCircle(center, w * 0.48, Paint()..color = AppColors.lightBlue);

    final robeRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.22, h * 0.62, w * 0.56, h * 0.34),
      topLeft: Radius.circular(w * 0.22),
      topRight: Radius.circular(w * 0.22),
    );
    canvas.drawRRect(robeRect, Paint()..color = AppColors.primaryBlue);

    final shawlPath = Path()
      ..moveTo(w * 0.32, h * 0.63)
      ..lineTo(w * 0.50, h * 0.84)
      ..lineTo(w * 0.68, h * 0.63)
      ..close();
    canvas.drawPath(shawlPath, Paint()..color = AppColors.warmGold);

    final skinPaint = Paint()..color = const Color(0xFFD69E66);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.43, h * 0.53, w * 0.14, h * 0.12),
        Radius.circular(w * 0.05),
      ),
      skinPaint,
    );

    canvas.drawCircle(Offset(w * 0.5, h * 0.43), w * 0.18, skinPaint);

    final mustachePath = Path()
      ..moveTo(w * 0.41, h * 0.47)
      ..quadraticBezierTo(w * 0.46, h * 0.44, w * 0.50, h * 0.47)
      ..quadraticBezierTo(w * 0.54, h * 0.44, w * 0.59, h * 0.47)
      ..quadraticBezierTo(w * 0.54, h * 0.50, w * 0.50, h * 0.485)
      ..quadraticBezierTo(w * 0.46, h * 0.50, w * 0.41, h * 0.47)
      ..close();
    canvas.drawPath(mustachePath, Paint()..color = const Color(0xFF2B1B12));

    final eyePaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawCircle(Offset(w * 0.44, h * 0.41), w * 0.022, eyePaint);
    canvas.drawCircle(Offset(w * 0.56, h * 0.41), w * 0.022, eyePaint);

    final smilePaint = Paint()
      ..color = const Color(0xFF4A2511)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.49),
        width: w * 0.11,
        height: w * 0.07,
      ),
      0.15,
      2.8,
      false,
      smilePaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.27, h * 0.15, w * 0.46, h * 0.18),
        Radius.circular(w * 0.12),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.29, h * 0.25, w * 0.42, h * 0.045),
      Paint()..color = AppColors.darkBlue,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
