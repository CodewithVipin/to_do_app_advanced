import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: const Color(0xFFF5EFE6),
  primaryColor: const Color(0xFF6F4E37),
  cardColor: const Color(0xFFFFF8F0),

  // 🌿 BODY TEXT — calm & modern
  textTheme: GoogleFonts.manropeTextTheme(ThemeData.light().textTheme).apply(
    bodyColor: const Color(0xFF4E342E),
    displayColor: const Color(0xFF3E2723),
  ),

  appBarTheme: AppBarTheme(
    backgroundColor: const Color(0xFFF5EFE6),
    elevation: 0,

    // ☕ TITLE — stylish but soft
    titleTextStyle: GoogleFonts.dmSerifDisplay(
      fontSize: 19, // smaller = soothing
      letterSpacing: 0.3, // subtle elegance
      color: const Color(0xFF3E2723),
    ),

    iconTheme: const IconThemeData(color: Color(0xFF6F4E37)),
  ),
);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF2B1E16),
  primaryColor: const Color(0xFFC9A66B),
  cardColor: const Color(0xFF3A2A20),

  // 🌿 BODY TEXT
  textTheme: GoogleFonts.manropeTextTheme(ThemeData.dark().textTheme).apply(
    bodyColor: const Color(0xFFEDE0D4),
    displayColor: const Color(0xFFEDE0D4),
  ),

  appBarTheme: AppBarTheme(
    backgroundColor: const Color(0xFF2B1E16),
    elevation: 0,

    titleTextStyle: GoogleFonts.dmSerifDisplay(
      fontSize: 19,
      letterSpacing: 0.3,
      color: const Color(0xFFEDE0D4),
    ),

    iconTheme: const IconThemeData(color: Color(0xFFC9A66B)),
  ),
);
