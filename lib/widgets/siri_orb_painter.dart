import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Quả cầu Siri Orb đa lớp chạy thuần GPU 120fps cho TNG AI Live
class SiriOrbWidget extends StatefulWidget {
  final bool activePulse;
  final double size;

  const SiriOrbWidget({
    super.key,
    this.activePulse = true,
    this.size = 240,
  });

  @override
  State<SiriOrbWidget> createState() => _SiriOrbWidgetState();
}

class _SiriOrbWidgetState extends State<SiriOrbWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          size: Size.square(widget.size),
          painter: _SiriOrbPainter(
            phase: _ctrl.value * math.pi * 2,
            energy: widget.activePulse ? 1.0 : 0.45,
          ),
        ),
      ),
    );
  }
}

class _SiriOrbPainter extends CustomPainter {
  final double phase;
  final double energy;

  const _SiriOrbPainter({required this.phase, required this.energy});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final baseR = size.width * 0.36;

    // Vầng hào quang ngoài
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color.fromRGBO(66, 133, 244, 0.35 * energy),
          Color.fromRGBO(155, 114, 203, 0.22 * energy),
          const Color(0x00000000),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.52));
    canvas.drawCircle(c, size.width * 0.52, haloPaint);

    // 4 cánh sóng năng lượng xoay lệch pha
    const blobs = [
      (Color(0xCC4285F4), 0.0, 14.0),
      (Color(0xCC9B72CB), 1.6, 12.0),
      (Color(0xCCD96570), 3.2, 13.0),
      (Color(0xBB38BDF8), 4.7, 11.0),
    ];

    for (final b in blobs) {
      final angle = phase + b.$2;
      final orbit = b.$3 * energy;
      final center = Offset(
        c.dx + math.cos(angle) * orbit,
        c.dy + math.sin(angle * 1.3) * orbit,
      );
      final r = baseR * (0.86 + 0.1 * math.sin(phase * 2 + b.$2) * energy);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [b.$1, b.$1.withAlpha(0)],
        ).createShader(Rect.fromCircle(center: center, radius: r))
        ..blendMode = BlendMode.plus;
      canvas.drawCircle(center, r, paint);
    }

    // Lõi kính phản xạ trung tâm
    final corePaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.35),
        colors: [
          Color(0xFFFFFFFF),
          Color(0xDDE0ECFF),
          Color(0x664285F4),
          Color(0x00000000),
        ],
        stops: [0.0, 0.22, 0.62, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: baseR * 0.88));
    canvas.drawCircle(c, baseR * 0.88, corePaint);
  }

  @override
  bool shouldRepaint(covariant _SiriOrbPainter old) =>
      old.phase != phase || old.energy != energy;
}
