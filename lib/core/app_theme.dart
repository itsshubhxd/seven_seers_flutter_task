import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- COLORS  ---
  static const Color primaryColor = Color(0xFF4CA95F); 
  static const Color scaffoldBackground = Color(0xFFF8F9FA); 
  static const Color textDark = Color(0xFF1D1D1D); 
  static const Color textGrey = Color(0xFF757575); 
  static const Color cardWhite = Colors.white;
  
  // --- THEME DATA ---
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: scaffoldBackground,
      primaryColor: primaryColor,
      
      
      textTheme: TextTheme(
        // Big Headings 
        displayLarge: GoogleFonts.poppins(
          fontSize: 22, 
          fontWeight: FontWeight.bold, 
          color: textDark,
          height: 1.2,
        ),
        // Section Titles 
        titleLarge: GoogleFonts.poppins(
          fontSize: 18, 
          fontWeight: FontWeight.w600, 
          color: textDark
        ),
        // Card Titles
        titleMedium: GoogleFonts.poppins(
          fontSize: 16, 
          fontWeight: FontWeight.w600, 
          color: textDark
        ),
        // Normal Body Text
        bodyMedium: GoogleFonts.poppins(
          fontSize: 13, 
          color: textGrey,
          fontWeight: FontWeight.w400,
        ),
        // Button Text
        labelLarge: GoogleFonts.poppins(
          fontSize: 14, 
          fontWeight: FontWeight.w600, 
          color: Colors.white
        ),
      ),

      // Global Button Style (The Pill Shape)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30), 
          ),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}