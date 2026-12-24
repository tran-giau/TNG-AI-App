import 'package:flutter/material.dart';

enum TngViewType { home, chat, search, library, notes }

class TngPalette {
  final bool isLight;
  final Color bgTop;
  final Color bgBottom;
  final Color surface;
  final Color glassFill;
  final Color popoverFillTop;
  final Color popoverFillBottom;
  final Color glassBorder;
  final Color specularTop;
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
    required this.popoverFillTop,
    required this.popoverFillBottom,
    required this.glassBorder,
    required this.specularTop,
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
    bgTop: Color(0xFF14192B),
    bgBottom: Color(0xFF070911),
    surface: Color(0xFF161925),
    glassFill: Color(0x52101422),
    popoverFillTop: Color(0xB3161A29),
    popoverFillBottom: Color(0xC20E111C),
    glassBorder: Color(0x2EFFFFFF),
    specularTop: Color(0x52FFFFFF),
    innerCard: Color(0x10FFFFFF),
    textMain: Color(0xFFEAECEF),
    textSub: Color(0xFF9499A6),
    accent: Color(0xFFA8C7FA),
    danger: Color(0xFFFF453A),
    userBubble: Color(0x28A8C7FA),
    userBubbleBorder: Color(0x45A8C7FA),
    divider: Color(0x1CFFFFFF),
  );

  static const light = TngPalette(
    isLight: true,
    bgTop: Color(0xFFF4F8FF),
    bgBottom: Color(0xFFE9F0FA),
    surface: Color(0xFFFFFFFF),
    glassFill: Color(0xB8FFFFFF),
    popoverFillTop: Color(0xCCFFFFFF),
    popoverFillBottom: Color(0xD4F0F6FF),
    glassBorder: Color(0x1F0F172A),
    specularTop: Color(0xF5FFFFFF),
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

/// Nền không gian 5 lớp thuần GPU (#tng-ios27-ambient-stage) chuyển mượt theo từng màn hình
class TngAmbientStage extends StatelessWidget {
  final TngViewType view;
  final Widget child;

  const TngAmbientStage({
    super.key,
    required this.view,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    final isLight = p.isLight;

    final List<_AmbOrb> orbs = switch (view) {
      TngViewType.home => isLight
          ? const [
              _AmbOrb(Alignment(-0.68, -0.78), 1.05, Color(0x305C94FF)),
              _AmbOrb(Alignment(0.72, -0.62), 0.95, Color(0x28A86CFF)),
              _AmbOrb(Alignment(0.05, 0.88), 1.10, Color(0x1EEC6A8A)),
            ]
          : const [
              _AmbOrb(Alignment(-0.68, -0.78), 1.05, Color(0x3D5C94FF)),
              _AmbOrb(Alignment(0.72, -0.62), 0.95, Color(0x30A86CFF)),
              _AmbOrb(Alignment(0.05, 0.88), 1.10, Color(0x20EC6A8A)),
            ],
      TngViewType.chat => isLight
          ? const [
              _AmbOrb(Alignment(-0.62, -0.72), 1.00, Color(0x284098FF)),
              _AmbOrb(Alignment(0.68, -0.52), 0.92, Color(0x202DD4BF)),
              _AmbOrb(Alignment(0.0, 0.84), 1.05, Color(0x226366F1)),
            ]
          : const [
              _AmbOrb(Alignment(-0.62, -0.72), 1.00, Color(0x344098FF)),
              _AmbOrb(Alignment(0.68, -0.52), 0.92, Color(0x222DD4BF)),
              _AmbOrb(Alignment(0.0, 0.84), 1.05, Color(0x246366F1)),
            ],
      TngViewType.search => isLight
          ? const [
              _AmbOrb(Alignment(0.0, -0.82), 1.05, Color(0x2E38BDF8)),
              _AmbOrb(Alignment(0.70, 0.56), 0.95, Color(0x226366F1)),
            ]
          : const [
              _AmbOrb(Alignment(0.0, -0.82), 1.05, Color(0x3838BDF8)),
              _AmbOrb(Alignment(0.70, 0.56), 0.95, Color(0x296366F1)),
            ],
      TngViewType.library => isLight
          ? const [
              _AmbOrb(Alignment(-0.65, -0.68), 1.00, Color(0x28A855F7)),
              _AmbOrb(Alignment(0.72, 0.65), 0.95, Color(0x2438BDF8)),
            ]
          : const [
              _AmbOrb(Alignment(-0.65, -0.68), 1.00, Color(0x34A855F7)),
              _AmbOrb(Alignment(0.72, 0.65), 0.95, Color(0x2C38BDF8)),
            ],
      TngViewType.notes => isLight
          ? const [
              _AmbOrb(Alignment(-0.55, -0.75), 1.00, Color(0x2AF59E0B)),
              _AmbOrb(Alignment(0.68, 0.72), 0.95, Color(0x223B82F6)),
            ]
          : const [
              _AmbOrb(Alignment(-0.55, -0.75), 1.00, Color(0x30F59E0B)),
              _AmbOrb(Alignment(0.68, 0.72), 0.95, Color(0x263B82F6)),
            ],
    };

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 620),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.32),
                radius: 1.25,
                colors: [p.bgTop, p.bgBottom],
              ),
            ),
          ),
        ),
        for (final orb in orbs)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: orb.alignment,
                    radius: orb.radius,
                    colors: [orb.color, orb.color.withValues(alpha: 0.0)],
                    stops: const [0.0, 0.72],
                  ),
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}

class _AmbOrb {
  final Alignment alignment;
  final double radius;
  final Color color;
  const _AmbOrb(this.alignment, this.radius, this.color);
}
