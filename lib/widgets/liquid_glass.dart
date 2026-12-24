import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import '../theme/tng_theme.dart';

/// Kính mờ Liquid Glass iOS 27 tăng tốc trực tiếp bằng GPU Impeller
class LiquidGlassBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;
  final Border? border;
  final List<BoxShadow>? shadows;

  const LiquidGlassBox({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blur = 18,
    this.padding,
    this.tintColor,
    this.border,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    final radius = BorderRadius.circular(borderRadius);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadows ??
            [
              BoxShadow(
                color: p.isLight
                    ? const Color(0x180F172A)
                    : const Color(0x66000000),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              color: tintColor ?? p.glassFill,
              border: border ?? Border.all(color: p.glassBorder, width: 1),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: p.isLight
                    ? [
                        const Color(0xD8FFFFFF),
                        const Color(0xB8F3F7FD),
                      ]
                    : [
                        const Color(0x22FFFFFF),
                        const Color(0x06FFFFFF),
                      ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Nút nhún lò xo vật lý SpringSimulation chuẩn iOS (không lag, không giật)
class SpringTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final void Function(Offset globalPos)? onTapWithOrigin;
  final double pressedScale;

  const SpringTap({
    super.key,
    required this.child,
    this.onTap,
    this.onTapWithOrigin,
    this.pressedScale = 0.92,
  });

  @override
  State<SpringTap> createState() => _SpringTapState();
}

class _SpringTapState extends State<SpringTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  Offset _lastTapPos = Offset.zero;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController.unbounded(vsync: this, value: 1.0);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _animateTo(double target, {double stiffness = 520, double damping = 26}) {
    final sim = SpringSimulation(
      SpringDescription(mass: 1, stiffness: stiffness, damping: damping),
      _ctrl.value,
      target,
      0,
    );
    _ctrl.animateWith(sim);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) {
        _lastTapPos = d.globalPosition;
        _animateTo(widget.pressedScale, stiffness: 900, damping: 38);
      },
      onTapUp: (d) {
        _lastTapPos = d.globalPosition;
        _animateTo(1.0);
        widget.onTap?.call();
        widget.onTapWithOrigin?.call(_lastTapPos);
      },
      onTapCancel: () => _animateTo(1.0),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => Transform.scale(
          scale: _ctrl.value.clamp(0.75, 1.12),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Chữ gradient chuyển sắc mượt 120fps trên GPU
class GradientGlowText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  const GradientGlowText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.center,
  });

  @override
  State<GradientGlowText> createState() => _GradientGlowTextState();
}

class _GradientGlowTextState extends State<GradientGlowText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final shift = _ctrl.value * 1.4 - 0.7;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(-1.0 + shift, -0.3),
            end: Alignment(1.0 + shift, 0.4),
            colors: const [
              Color(0xFF4285F4),
              Color(0xFF9B72CB),
              Color(0xFFD96570),
              Color(0xFF9B72CB),
              Color(0xFF4285F4),
            ],
          ).createShader(bounds),
          child: child,
        );
      },
      child: Text(widget.text, style: widget.style, textAlign: widget.textAlign),
    );
  }
}

/// Hộp thoại bung/thu chuẩn iOS 18 (0.02 <-> 1) từ đúng tọa độ chạm [origin],
/// tự động giữ tâm chuẩn ngay cả khi bàn phím ảo bật/tắt (không bao giờ lệch dưới!)
Future<T?> showIosMorphDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Offset? origin,
  bool barrierDismissible = true,
}) {
  final media = MediaQuery.of(context);
  final screenSize = media.size;
  final center = Offset(screenSize.width * 0.5, screenSize.height * 0.5);
  final tap = origin ?? center;
  final dx = tap.dx - center.dx;
  final dy = tap.dy - center.dy;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Đóng hộp thoại',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (ctx, _, __) => SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 16,
            bottom: 16 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Material(
            color: Colors.transparent,
            child: builder(ctx),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) {
      final isForward = anim.status != AnimationStatus.reverse;
      final curved = CurvedAnimation(
        parent: anim,
        curve: isForward ? Curves.easeOutBack : Curves.easeInCubic,
      );
      final t = curved.value;
      final scale = (0.02 + 0.98 * t).clamp(0.02, 1.08);
      final offsetX = dx * (1.0 - t.clamp(0.0, 1.0));
      final offsetY = dy * (1.0 - t.clamp(0.0, 1.0));
      final fade = CurvedAnimation(
        parent: anim,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ).value;

      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 10 * fade,
                  sigmaY: 10 * fade,
                ),
                child: Container(
                  color: Color.fromRGBO(6, 8, 16, 0.48 * fade),
                ),
              ),
            ),
          ),
          Opacity(
            opacity: fade.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(offsetX, offsetY),
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            ),
          ),
        ],
      );
    },
  );
}
