import 'package:flutter/material.dart';

class TngPalette {
  final bool isLight;
  final Color bgTop;
  final Color bgBottom;
  final Color surface;
  final Color glassFill;
  final Color glassBorder;
  final Color innerCard;
  final Color textMain;
  final Color textSub;
  final Color accent;
  final Color danger;
  final Color userBubble;
  final Color userBubbleBorder;
  final Color divider;

  const TngPalette({
    required this.isLight,
    required this.bgTop,
    required this.bgBottom,
    required this.surface,
    required this.glassFill,
    required this.glassBorder,
    required this.innerCard,
    required this.textMain,
    required this.textSub,
    required this.accent,
    required this.danger,
    required this.userBubble,
    required this.userBubbleBorder,
    required this.divider,
  });

  static const dark = TngPalette(
    isLight: false,
    bgTop: Color(0xFF181B28),
    bgBottom: Color(0xFF090A0F),
    surface: Color(0xFF161925),
    glassFill: Color(0xB81E202B),
    glassBorder: Color(0x24FFFFFF),
    innerCard: Color(0x0FFFFFFF),
    textMain: Color(0xFFEAECEF),
    textSub: Color(0xFF9499A6),
    accent: Color(0xFFA8C7FA),
    danger: Color(0xFFFF453A),
    userBubble: Color(0x28A8C7FA),
    userBubbleBorder: Color(0x45A8C7FA),
    divider: Color(0x18FFFFFF),
  );

  static const light = TngPalette(
    isLight: true,
    bgTop: Color(0xFFF4F7FB),
    bgBottom: Color(0xFFE4EBF6),
    surface: Color(0xFFFFFFFF),
    glassFill: Color(0xCCFFFFFF),
    glassBorder: Color(0x220F172A),
    innerCard: Color(0x0B0F172A),
    textMain: Color(0xFF102A43),
    textSub: Color(0xFF627D98),
    accent: Color(0xFF005BB5),
    danger: Color(0xFFD93025),
    userBubble: Color(0x1D0076D2),
    userBubbleBorder: Color(0x3D0076D2),
    divider: Color(0x140F172A),
  );

  static const List<Color> aiGradient = [
    Color(0xFF4285F4),
    Color(0xFF9B72CB),
    Color(0xFFD96570),
  ];

  static TngPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.light ? light : dark;
  }
}

class TngTheme {
  static ThemeData build(bool isLight) {
    final p = isLight ? TngPalette.light : TngPalette.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: isLight ? Brightness.light : Brightness.dark,
      scaffoldBackgroundColor: p.bgBottom,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: isLight ? Brightness.light : Brightness.dark,
      ),
      fontFamily: 'sans-serif',
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
    );
  }
}
