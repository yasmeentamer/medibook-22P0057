import 'package:flutter/material.dart';

const Color kTeal = Color(0xFF00897B);
const Color kBackground = Color(0xFFF5F5F5);
const Color kGrey = Color(0xFF757575); 
const Color kTint = Color(0xFFE0F2F1); 
const Color kError = Colors.red;             

const TextStyle kNameStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
const TextStyle kSecondaryStyle = TextStyle(fontSize: 14, color: kGrey);
const TextStyle kErrorStyle = TextStyle(color: kError);

const TextStyle kNameStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
const TextStyle kSecondaryStyle = TextStyle(fontSize: 14, color: kGrey);
const TextStyle kErrorStyle = TextStyle(color: kError);
final BorderRadius kRadius = BorderRadius.circular(8);

ThemeData buildTheme() {
  final buttonShape = RoundedRectangleBorder(borderRadius: kRadius);
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kTeal,
      primary: kTeal,
      error: kError,
    ),
    scaffoldBackgroundColor: kBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: kTeal,
      foregroundColor: Colors.white,
    ),
    
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kTeal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: kTeal,
        minimumSize: const Size.fromHeight(48),
        shape: buttonShape,
        side: const BorderSide(color: kTeal),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: kRadius),
      errorStyle: kErrorStyle, 
    ),
  );
}