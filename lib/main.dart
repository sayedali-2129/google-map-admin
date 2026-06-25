import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'providers/zone_provider.dart';
import 'screens/shell_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ZoneProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Premium dark design system color scheme
    const backgroundColor = Color(0xFF0B0F19);
    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6366F1), // Modern Indigo primary
      brightness: Brightness.dark,
      primary: const Color(0xFF6366F1),
      secondary: const Color(0xFF8B5CF6), // Violet accent
      tertiary: const Color(0xFF10B981), // Emerald green success color
      error: const Color(0xFFF43F5E), // Rose red warning color
      surface: const Color(0xFF111827), // Slate 800 surfaces
    );

    return MaterialApp(
      title: 'GeoFood Geofence Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: darkColorScheme,
        scaffoldBackgroundColor: backgroundColor,
        
        // Premium Typography using Google Fonts
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme.copyWith(
            displayLarge: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            displayMedium: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            displaySmall: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            headlineLarge: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            headlineMedium: GoogleFonts.outfit(fontWeight: FontWeight.w600),
            headlineSmall: GoogleFonts.outfit(fontWeight: FontWeight.w600),
            titleLarge: GoogleFonts.outfit(fontWeight: FontWeight.w600),
            titleMedium: GoogleFonts.outfit(fontWeight: FontWeight.w500),
            titleSmall: GoogleFonts.outfit(fontWeight: FontWeight.w500),
          ),
        ),

        // Custom card styling
        cardTheme: CardThemeData(
          color: darkColorScheme.surface,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF1F2937), width: 1),
          ),
        ),

        // Button styles
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: darkColorScheme.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey[200],
            side: const BorderSide(color: Color(0xFF374151)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const ShellScreen(),
    );
  }
}
