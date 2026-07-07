import 'package:flutter/material.dart';

// الألوان الرئيسية
const Color kYellow = Color(0xFFFFC107);
const Color kYellowDark = Color(0xFFFFB300);
const Color kYellowLight = Color(0xFFFFF8E1);
const Color kBlack = Color(0xFF1A1A1A);
const Color kDarkGrey = Color(0xFF2C2C2C);
const Color kLightGrey = Color(0xFFF5F5F5);
const Color kGrey = Color(0xFF9E9E9E);
const Color kWhite = Color(0xFFFFFFFF);
const Color kGreen = Color(0xFF4CAF50);
const Color kRed = Color(0xFFE53935);

// اسم التطبيق
const String kAppNameAr = 'رحلة';
const String kAppNameEn = 'Rehla';
const String kAppTagline = 'رحلتك... راحتنا';

final ThemeData theme = ThemeData(
  useMaterial3: false,
  primaryColor: kYellow,
  scaffoldBackgroundColor: kWhite,
  colorScheme: const ColorScheme.light(
    primary: kYellow,
    secondary: kYellowDark,
    surface: kWhite,
    onPrimary: kBlack,
    onSecondary: kBlack,
    onSurface: kBlack,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: kWhite,
    foregroundColor: kBlack,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: kBlack,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
    iconTheme: IconThemeData(color: kBlack),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kYellow,
      foregroundColor: kBlack,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
      elevation: 0,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: kBlack,
      side: const BorderSide(color: kYellow, width: 1.5),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: kYellowDark,
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: kLightGrey,
    hintStyle: const TextStyle(color: kGrey, fontSize: 13),
    prefixIconColor: kGrey,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kYellow, width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFEEEEEE), width: 1),
    ),
  ),
  cardTheme: CardThemeData(
    color: kWhite,
    elevation: 2,
    shadowColor: Colors.black12,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: kWhite,
    selectedItemColor: kYellow,
    unselectedItemColor: kGrey,
    selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
    unselectedLabelStyle: TextStyle(fontSize: 11),
    elevation: 8,
    type: BottomNavigationBarType.fixed,
  ),
  dividerColor: const Color(0xFFEEEEEE),
  textTheme: ThemeData().textTheme.copyWith(
        bodyLarge: const TextStyle(fontSize: 14, color: kBlack),
        bodyMedium: const TextStyle(fontSize: 13, color: kDarkGrey),
        displayLarge: const TextStyle(
          fontSize: 36,
          color: kBlack,
          fontWeight: FontWeight.w900,
        ),
      ),
);
