import 'package:material_ui/material_ui.dart';

/// Purple, blue and white Material 3 palette for StrengthSpotter.
class AppPalette {
  static const Color purple = Color(0xFF6750A4);
  static const Color deepPurple = Color(0xFF4527A0);
  static const Color violet = Color(0xFF7C4DFF);
  static const Color blue = Color(0xFF2563EB);
  static const Color lightBlue = Color(0xFF60A5FA);
  static const Color white = Color(0xFFFFFFFF);
  static const Color softLavender = Color(0xFFF3EEFF);
  static const Color softBlue = Color(0xFFEAF2FF);

  static const List<Color> strengthColors = <Color>[
    Color(0xFF7C4DFF),
    Color(0xFF2563EB),
    Color(0xFF0D9488),
    Color(0xFFDB2777),
    Color(0xFFEA580C),
    Color(0xFF16A34A),
    Color(0xFF9333EA),
    Color(0xFF0284C7),
    Color(0xFFE11D48),
    Color(0xFFCA8A04),
    Color(0xFF4F46E5),
    Color(0xFF059669),
  ];

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[deepPurple, violet, blue],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[softLavender, softBlue],
  );
}

ThemeData buildLightTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: AppPalette.purple,
    brightness: Brightness.light,
    primary: AppPalette.purple,
    secondary: AppPalette.blue,
    surface: AppPalette.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF8F7FD),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppPalette.deepPurple,
      titleTextStyle: TextStyle(
        color: AppPalette.deepPurple,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppPalette.white,
      indicatorColor: AppPalette.softLavender,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((Set<WidgetState> states) {
        final bool selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppPalette.purple : Colors.grey.shade600,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((Set<WidgetState> states) {
        return IconThemeData(
          color: states.contains(WidgetState.selected) ? AppPalette.purple : Colors.grey.shade600,
        );
      }),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: AppPalette.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppPalette.purple,
        foregroundColor: AppPalette.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppPalette.purple,
        side: const BorderSide(color: AppPalette.purple),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF5F3FC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppPalette.purple, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    ),
  );
}

ThemeData buildDarkTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: AppPalette.purple,
    brightness: Brightness.dark,
    primary: const Color(0xFFBCA8FF),
    secondary: const Color(0xFF8AB4FF),
    surface: const Color(0xFF1D1B2B),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFF141221),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Color(0xFFE8E3FF),
      titleTextStyle: TextStyle(
        color: Color(0xFFE8E3FF),
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1D1B2B),
      indicatorColor: const Color(0xFF352C55),
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((Set<WidgetState> states) {
        final bool selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? const Color(0xFFCDBBFF) : Colors.grey.shade400,
        );
      }),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFF211E31),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppPalette.violet,
        foregroundColor: AppPalette.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFCDBBFF),
        side: const BorderSide(color: Color(0xFF7C6BA8)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF29253C),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFBCA8FF), width: 1.6),
      ),
    ),
  );
}
