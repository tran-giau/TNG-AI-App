import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import '../theme/tng_theme.dart';

/// Kính mờ Liquid Glass iOS 27 tăng tốc trực tiếp bằng GPU Impeller với viền sáng specular
class LiquidGlassBox extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;
  final Border? border;
  final List<BoxShadow>? shadows;
  final bool translucentPopover;

  const LiquidGlassBox({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blur = 18,
    this.padding,
    this.tintColor,
    this.border,
    this.shadows,
    this.translucentPopover = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    final radius = BorderRadius.circular(borderRadius);
    final gradColors = translucentPopover
        ? [p.popoverFillTop, p.popoverFillBottom]
        : (p.isLight
            ? const [Color(0xC8FFFFFF), Color(0xB0F0F6FF)]
            : const [Color(0x9E171B2B), Color(0xB00E111D)]);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadows ??
            [
              BoxShadow(
                color: p.isLight
                    ? const Color(0x1C0F172A)
                    : const Color(0x70000000),
                blurRadius: translucentPopover ? 32 : 24,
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
              color: tintColor,
              border: border ??
                  Border.all(
                    color: p.isLight
                        ? const Color(0x220F172A)
                        : const Color(0x36FFFFFF),
                    width: 1,
                  ),
              gradient: tintColor != null
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradColors,
                    ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Viên thuốc kính nổi Header chuẩn V257 (button.tng-brand-pill / .tng-header-right-pill)
class LiquidPillBox extends StatelessWidget {
  final Widget child;
  final double height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final double blur;

  const LiquidPillBox({
    super.key,
    required this.child,
    this.height = 44,
    this.width,
    this.padding,
    this.blur = 16,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    final radius = BorderRadius.circular(999);
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: p.isLight
                ? const Color(0x160F172A)
                : const Color(0x68000000),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: p.isLight
                    ? const [Color(0xD8FFFFFF), Color(0xB8EEF4FC)]
                    : const [Color(0x521E253D), Color(0x66101422)],
              ),
              border: Border.all(
                color: p.isLight
                    ? const Color(0x240F172A)
                    : const Color(0x38FFFFFF),
                width: 1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Biểu tượng 3D Liquid Glass iOS 27 dùng cho Sidebar, Chip và Menu Cài đặt
class TngIconBadge3D extends StatelessWidget {
  final IconData icon;
  final List<Color> gradient;
  final double size;
  final double iconSize;
  final Color iconColor;

  const TngIconBadge3D({
    super.key,
    required this.icon,
    required this.gradient,
    this.size = 26,
    this.iconSize = 15,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        border: Border.all(color: const Color(0x48FFFFFF), width: 0.75),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withValues(alpha: 0.36),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: iconSize, color: iconColor),
    );
  }
}

/// Nút nhún lò xo vật lý SpringSimulation chuẩn iOS 18 (mượt 120fps, không giật)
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
    this.pressedScale = 0.91,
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

/// Nút tròn phát sáng nhịp thở nhẹ cho Live AI / Gửi (ai-breathe-btn / ai-breathe-send)
class BreathingGlowCircle extends StatefulWidget {
  final Widget child;
  final List<Color> gradient;
  final Color glowColor;
  final double size;

  const BreathingGlowCircle({
    super.key,
    required this.child,
    required this.gradient,
    required this.glowColor,
    this.size = 38,
  });

  @override
  State<BreathingGlowCircle> createState() => _BreathingGlowCircleState();
}

class _BreathingGlowCircleState extends State<BreathingGlowCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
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
        final t = _ctrl.value;
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.gradient,
            ),
            border: Border.all(color: const Color(0x45FFFFFF), width: 0.9),
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withValues(alpha: 0.28 + 0.34 * t),
                blurRadius: 10 + 10 * t,
                spreadRadius: 0.5 + 1.2 * t,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Chữ gradient chuyển sắc mượt 120fps trên GPU (giống .greeting h1)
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

/// Một mục hành động trong Menu 3 chấm / Menu nổi kính trong suốt
class TngMenuAction {
  final IconData icon;
  final String label;
  final String? badge;
  final bool isDanger;
  final Color? iconColor;
  final List<Color>? badgeGradient;
  final VoidCallback onTap;

  const TngMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.isDanger = false,
    this.iconColor,
    this.badgeGradient,
  });
}

/// Menu nổi kính trong suốt chuẩn PC (neo sát nút 3 chấm, không đục nền, không làm tối màn hình)
Future<void> showAnchoredGlassMenu({
  required BuildContext context,
  required Offset origin,
  required List<TngMenuAction> actions,
  double width = 248,
  Widget? footer,
}) {
  final media = MediaQuery.of(context);
  final screen = media.size;
  final estHeight = actions.length * 48.0 + (footer != null ? 92.0 : 16.0);
  final preferRight = origin.dx + width <= screen.width - 12;
  final left = preferRight
      ? origin.dx.clamp(12.0, (screen.width - width - 12.0).clamp(12.0, screen.width))
      : (origin.dx - width).clamp(12.0, (screen.width - width - 12.0).clamp(12.0, screen.width));
  final openAbove = origin.dy + estHeight > screen.height - media.padding.bottom - 16;
  final top = openAbove
      ? (origin.dy - estHeight - 8).clamp(media.padding.top + 12.0, screen.height - 80.0)
      : (origin.dy + 8).clamp(media.padding.top + 12.0, screen.height - estHeight - 16.0);

  final alignX = preferRight ? -0.9 : 0.9;
  final alignY = openAbove ? 0.9 : -0.9;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Đóng menu',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (ctx, _, __) {
      final p = TngPalette.of(ctx);
      return Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => Navigator.of(ctx).pop(),
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            left: left,
            top: top,
            width: width,
            child: Material(
              color: Colors.transparent,
              child: LiquidGlassBox(
                borderRadius: 24,
                blur: 22,
                translucentPopover: true,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < actions.length; i++) ...[
                      _AnchoredMenuRow(
                        action: actions[i],
                        palette: p,
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          actions[i].onTap();
                        },
                      ),
                      if (i < actions.length - 1)
                        Divider(
                          height: 1,
                          thickness: 0.5,
                          color: p.divider,
                        ),
                    ],
                    if (footer != null) ...[
                      Divider(height: 1, thickness: 0.5, color: p.divider),
                      footer,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (ctx, anim, _, child) {
      final isForward = anim.status != AnimationStatus.reverse;
      final curved = CurvedAnimation(
        parent: anim,
        curve: isForward ? Curves.easeOutBack : Curves.easeInCubic,
      );
      final fade = CurvedAnimation(
        parent: anim,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ).value;
      final scale = (0.04 + 0.96 * curved.value).clamp(0.04, 1.05);
      return Opacity(
        opacity: fade.clamp(0.0, 1.0),
        child: Transform.scale(
          alignment: Alignment(alignX, alignY),
          scale: scale,
          child: child,
        ),
      );
    },
  );
}

class _AnchoredMenuRow extends StatelessWidget {
  final TngMenuAction action;
  final TngPalette palette;
  final VoidCallback onPressed;

  const _AnchoredMenuRow({
    required this.action,
    required this.palette,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final color = action.isDanger ? palette.danger : palette.textMain;
    return SpringTap(
      pressedScale: 0.96,
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11.5),
        child: Row(
          children: [
            if (action.badgeGradient != null)
              TngIconBadge3D(
                icon: action.icon,
                gradient: action.badgeGradient!,
                size: 24,
                iconSize: 13.5,
              )
            else
              Icon(
                action.icon,
                size: 19,
                color: action.iconColor ?? (action.isDanger ? palette.danger : palette.accent),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                action.label,
                style: TextStyle(
                  color: color,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (action.badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.userBubble,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: palette.userBubbleBorder),
                ),
                child: Text(
                  action.badge!,
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Thông báo nổi dạng viên thuốc kính trên đầu màn hình (#tng-priv-toast)
void showTngToast(BuildContext context, String message, {bool isDanger = false}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) {
      final p = TngPalette.of(ctx);
      return Positioned(
        top: MediaQuery.of(ctx).padding.top + 14,
        left: 20,
        right: 20,
        child: IgnorePointer(
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                builder: (_, v, child) => Opacity(
                  opacity: v.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, -14 * (1 - v)),
                    child: Transform.scale(scale: 0.92 + 0.08 * v, child: child),
                  ),
                ),
                child: LiquidPillBox(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isDanger ? Icons.error_outline_rounded : Icons.check_circle_rounded,
                        size: 17,
                        color: isDanger ? p.danger : p.accent,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          message,
                          style: TextStyle(
                            color: p.textMain,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 2100), () {
    if (entry.mounted) entry.remove();
  });
}

/// Hộp thoại bung/thu chuẩn iOS 18 (0.02 <-> 1) từ đúng tọa độ chạm [origin],
/// tự động giữ tâm chuẩn ngay cả khi bàn phím ảo bật/tắt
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
            left: 16,
            right: 16,
            top: 14,
            bottom: 14 + MediaQuery.of(ctx).viewInsets.bottom,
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
      final scale = (0.02 + 0.98 * t).clamp(0.02, 1.06);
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
                  color: Color.fromRGBO(6, 8, 16, 0.46 * fade),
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
