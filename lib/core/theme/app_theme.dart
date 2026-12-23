import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class AppTheme {
  AppTheme._();

  // Status colors helper
  static Color getSuccessColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFB7A45B) // Taken (Success)
        : const Color(0xFFA3914E); // Taken (Dark Success)
  }

  static Color getWarningColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFE7A83E) // Upcoming (Accent)
        : const Color(0xFFE5B45B); // Upcoming (Dark Accent)
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFB85C38), // Terracotta primary
        onPrimary: Colors.white,
        secondary: Color(0xFFD98B68), // Primary Light
        onSecondary: Colors.white,
        tertiary: Color(0xFFE7A83E), // Soft Gold Accent
        onTertiary: Colors.white,
        error: Color(0xFFB94A48), // Error
        onError: Colors.white,
        surface: Color(0xFFFFFDFC), // Cream Surface
        onSurface: Color(0xFF292521), // Primary Text Dark Charcoal
        onSurfaceVariant: Color(0xFF756E66), // Secondary Text
        outline: Color(0xFFE9DFD2), // Border
        outlineVariant: Color(0xFFE9DFD2),
        primaryContainer: Color(0xFFF6E7DB), // Soft warm pill / container background
        onPrimaryContainer: Color(0xFFB85C38),
      ),
      scaffoldBackgroundColor: const Color(0xFFF6F1E8), // Warm Sand Background
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: Color(0xFF292521), fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: Color(0xFF292521), fontWeight: FontWeight.bold),
        headlineSmall: TextStyle(color: Color(0xFF292521), fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: Color(0xFF292521), fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: Color(0xFF292521), fontWeight: FontWeight.w600),
        titleSmall: TextStyle(color: Color(0xFF292521), fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: Color(0xFF292521)),
        bodyMedium: TextStyle(color: Color(0xFF292521)),
        bodySmall: TextStyle(color: Color(0xFF756E66)),
        labelLarge: TextStyle(color: Color(0xFF756E66)),
        labelMedium: TextStyle(color: Color(0xFF756E66)),
        labelSmall: TextStyle(color: Color(0xFF756E66)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18), // Rounded corners 18px
          side: const BorderSide(
            color: Color(0xFFE9DFD2), // Border
            width: 1,
          ),
        ),
        color: const Color(0xFFFFFDFC),
        clipBehavior: Clip.antiAliasWithSaveLayer,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF292521)),
        titleTextStyle: TextStyle(
          color: Color(0xFF292521),
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFFFDFC), // Background
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), // Rounded inputs 14px
          borderSide: const BorderSide(color: Color(0xFFE9DFD2), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE9DFD2), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD98B68), width: 1.5), // Focus color
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFB94A48), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: const Color(0xFFB85C38), // Primary Terracotta
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14), // Rounded buttons 14px
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        shape: const CircleBorder(),
        backgroundColor: const Color(0xFFB85C38),
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 2,
        backgroundColor: const Color(0xFFFFFDFC), // Surface
        indicatorColor: const Color(0xFFF6E7DB), // pill/background
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 70,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFFB85C38)); // Selected Terracotta
          }
          return const IconThemeData(color: Color(0xFF756E66)); // Inactive
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: Color(0xFFB85C38),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: Color(0xFF756E66),
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFFFFFDFC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFD47A55), // Primary Terracotta Dark
        onPrimary: Colors.black,
        secondary: Color(0xFFE09A78), // Primary Light Dark
        onSecondary: Colors.black,
        tertiary: Color(0xFFE5B45B), // Soft Gold Accent Dark
        onTertiary: Colors.black,
        error: Color(0xFFE06B67), // Error Dark
        onError: Colors.black,
        surface: Color(0xFF24201D), // Surface / Cards Dark
        onSurface: Color(0xFFF5EFE8), // Primary Text Dark
        onSurfaceVariant: Color(0xFFB9AEA3), // Secondary Text Dark
        outline: Color(0xFF3A332E), // Border / Divider Dark
        outlineVariant: Color(0xFF3A332E),
        primaryContainer: Color(0xFF2D2824), // Elevated Surface
        onPrimaryContainer: Color(0xFFD47A55),
      ),
      scaffoldBackgroundColor: const Color(0xFF181513), // Background Dark
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: Color(0xFFF5EFE8), fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: Color(0xFFF5EFE8), fontWeight: FontWeight.bold),
        headlineSmall: TextStyle(color: Color(0xFFF5EFE8), fontWeight: FontWeight.bold),
        titleLarge: TextStyle(color: Color(0xFFF5EFE8), fontWeight: FontWeight.bold),
        titleMedium: TextStyle(color: Color(0xFFF5EFE8), fontWeight: FontWeight.w600),
        titleSmall: TextStyle(color: Color(0xFFF5EFE8), fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: Color(0xFFF5EFE8)),
        bodyMedium: TextStyle(color: Color(0xFFF5EFE8)),
        bodySmall: TextStyle(color: Color(0xFFB9AEA3)),
        labelLarge: TextStyle(color: Color(0xFFB9AEA3)),
        labelMedium: TextStyle(color: Color(0xFFB9AEA3)),
        labelSmall: TextStyle(color: Color(0xFFB9AEA3)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18), // Rounded corners 18px
          side: const BorderSide(
            color: Color(0xFF3A332E), // Border Dark
            width: 1,
          ),
        ),
        color: const Color(0xFF24201D), // Surface Dark
        clipBehavior: Clip.antiAliasWithSaveLayer,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: Color(0xFFF5EFE8)),
        titleTextStyle: TextStyle(
          color: Color(0xFFF5EFE8),
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2D2824), // Elevated Surface for inputs
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), // Rounded inputs 14px
          borderSide: const BorderSide(color: Color(0xFF3A332E), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF3A332E), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE09A78), width: 1.5), // Focus color
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE06B67), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: const Color(0xFFD47A55), // Primary Terracotta Dark
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14), // Rounded buttons 14px
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        shape: const CircleBorder(),
        backgroundColor: const Color(0xFFD47A55),
        foregroundColor: Colors.black,
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 2,
        backgroundColor: const Color(0xFF24201D), // Surface / Cards Dark
        indicatorColor: const Color(0xFF2D2824), // pill/background
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 70,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFFD47A55));
          }
          return const IconThemeData(color: Color(0xFFB9AEA3));
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: Color(0xFFD47A55),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: Color(0xFFB9AEA3),
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF24201D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}
