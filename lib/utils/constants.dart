import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

class AppColors {
  // Velvet Pulse Palette
  static const Color background = Color(0xFF0E0E0E);
  static const Color surface = Color(0xFF131313);
  static const Color surfaceBright = Color(0xFF2C2C2C);
  
  // High-Saturation Accents
  static const Color primary = Color(0xFFFF8C93);
  static const Color primaryDim = Color(0xFFE51245);
  static const Color secondary = Color(0xFFFF2D55);
  
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDim],
    stops: [0.0, 1.0],
  );

  static const LinearGradient scrimGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Colors.transparent,
      Colors.black12,
      Colors.black45,
      Colors.black87,
    ],
    stops: [0.0, 0.4, 0.7, 1.0],
  );

  static Color glassBackground(double opacity) => 
      const Color(0xFF262626).withAlpha((opacity * 255).toInt());
}

class AppTextStyles {
  // Editorial Typography (Inter)
  static TextStyle get handle => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: Colors.white,
  );

  static TextStyle get body => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Colors.white.withAlpha(230),
  );

  static TextStyle get metadata => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: Colors.white70,
  );

  static TextStyle get actionLabel => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );
}

class AppGlass {
  static const double blurX = 25.0;
  static const double blurY = 25.0;
  
  static Widget blur({required Widget child, double opacity = 0.5}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurX, sigmaY: blurY),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassBackground(opacity),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withAlpha(25),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class AppConstants {
  static const double spacingLeft = 16.0;
  static const double spacingRight = 10.0;
  static const double orbSize = 50.0;
}
