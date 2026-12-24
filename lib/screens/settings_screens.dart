import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tng_models.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';
import 'account_manage_screen.dart';
import 'notes_and_library_screen.dart';
import 'utilities_apps_screen.dart';

void openSubscriptionScreen(BuildContext context, AppState state) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => _SubscriptionScreen(state: state)),
  );
}

void openNotebookLmScreen(BuildContext context, AppState state) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => _NotebookLmScreen(state: state)),
  );
}

/// Menu nổi Cài đặt và trợ giúp (#set-menu) chuẩn 1:1 V257:
/// Gồm đủ 11 mục, Giao diện (Sáng/Tối) & Trợ giúp bung mượt tại chỗ, cùng thanh mini Thời tiết • Lịch • Đồng hồ
Future<void> showSettingsFloatingMenu({
  required BuildContext context,
  required AppState state,
  required Offset origin,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Đóng Cài đặt',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, _, __) => _SettingsFloatingMenuOverlay(
      state: state,
      rootContext: context,
    ),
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
      final scale = (0.04 + 0.96 * curved.value).clamp(0.04, 1.04);
      return Opacity(
        opacity: fade.clamp(0.0, 1.0),
        child: Transform.scale(
          alignment: const Alignment(-0.85, 0.92),
          scale: scale,
          child: child,
        ),
      );
    },
  );
}

class _SettingsFloatingMenuOverlay extends StatefulWidget {
  final AppState state;
  final BuildContext rootContext;
  const _SettingsFloatingMenuOverlay({
    required this.state,
    required this.rootContext,
  });

  @override
  State<_SettingsFloatingMenuOverlay> createState() =>
      _SettingsFloatingMenuOverlayState();
}

class _SettingsFloatingMenuOverlayState
    extends State<_SettingsFloatingMenuOverlay> {
  bool _themeExpanded = false;
  bool _helpExpanded = false;

  void _navPush(Widget page) {
    Navigator.of(context).pop();
    Navigator.of(widget.rootContext).pop(); // đóng Drawer
    Navigator.of(widget.rootContext).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _openInstructionDialog(Offset origin) {
    Navigator.of(context).pop();
    final ctrl = TextEditingController(text: widget.state.customInstruction);
    showIosMorphDialog(
      context: widget.rootContext,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 28,
          translucentPopover: true,
          padding: const EdgeInsets.all(22),
          child: SizedBox(
            width: 344,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const TngIconBadge3D(
                  icon: Icons.psychology_alt_rounded,
                  gradient: [Color(0xFF60A5FA), Color(0xFF9B72CB)],
                  size: 46,
                  iconSize: 24,
                ),
                const SizedBox(height: 12),
                Text(
                  'Trí thông minh cá nhân',
                  style: TextStyle(
                    color: p.textMain,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Chỉ dẫn riêng giúp TNG AI ghi nhớ phong cách trả lời phù hợp với bạn.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textSub, fontSize: 13),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: ctrl,
                  maxLines: 4,
                  style: TextStyle(color: p.textMain, fontSize: 14.5),
                  decoration: InputDecoration(
                    hintText:
                        'VD: Trả lời ngắn gọn, giải thích dễ hiểu, ưu tiên ví dụ code...',
                    hintStyle: TextStyle(color: p.textSub),
                    filled: true,
                    fillColor: p.innerCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: p.glassBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text('Hủy', style: TextStyle(color: p.textSub)),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.accent,
                          foregroundColor:
                              p.isLight ? Colors.white : Colors.black,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () async {
                          await widget.state
                              .setCustomInstruction(ctrl.text.trim());
                          if (ctx.mounted) {
                            showTngToast(ctx, 'Đã lưu Trí thông minh cá nhân');
                            Navigator.pop(ctx);
                          }
                        },
                        child: const Text('Lưu'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxMenuH = (media.size.height - media.padding.top - media.padding.bottom - 76)
        .clamp(320.0, 620.0);

    return AnimatedBuilder(
      animation: widget.state,
      builder: (ctx, _) {
        final p = TngPalette.of(ctx);
        final now = DateTime.now();
        String pad(int v) => v.toString().padLeft(2, '0');
        final timeStr = '${pad(now.hour)}:${pad(now.minute)}';
        final dateStr = '${pad(now.day)}/${pad(now.month)}';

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
              left: 14,
              bottom: media.padding.bottom + 54,
              width: (media.size.width - 28).clamp(280.0, 344.0),
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxMenuH),
                  child: LiquidGlassBox(
                    borderRadius: 24,
                    blur: 22,
                    translucentPopover: true,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _SetMenuRow(
                            icon: Icons.history_rounded,
                            gradient: const [Color(0xFF38BDF8), Color(0xFF2563EB)],
                            label: 'Hoạt động',
                            onTap: (_) => _navPush(_ActivityScreen(state: widget.state)),
                          ),
                          _SetMenuRow(
                            icon: Icons.auto_awesome_rounded,
                            gradient: const [Color(0xFF60A5FA), Color(0xFF9B72CB)],
                            label: 'Trí thông minh cá nhân',
                            onTap: _openInstructionDialog,
                          ),
                          _SetMenuRow(
                            icon: Icons.folder_copy_rounded,
                            gradient: const [Color(0xFF38BDF8), Color(0xFF0284C7)],
                            label: 'Nhập bộ nhớ vào TNG AI',
                            badge: 'Mới',
                            onTap: (_) => _navPush(_ImportMemoryScreen(state: widget.state)),
                          ),
                          _SetMenuRow(
                            icon: Icons.event_repeat_rounded,
                            gradient: const [Color(0xFFF59E0B), Color(0xFFEF4444)],
                            label: 'Hành động đã lên lịch',
                            badge: widget.state.routines.isEmpty
                                ? null
                                : '${widget.state.routines.length}',
                            onTap: (_) => _navPush(_RoutinesScreen(state: widget.state)),
                          ),
                          _SetMenuRow(
                            icon: Icons.link_rounded,
                            gradient: const [Color(0xFF34D399), Color(0xFF059669)],
                            label: 'Đường liên kết công khai của bạn',
                            onTap: (_) => _navPush(_PublicLinksScreen(state: widget.state)),
                          ),

                          // 6. Giao diện (Accordion bung mượt tại chỗ Sáng / Tối)
                          _SetAccordionRow(
                            icon: Icons.format_paint_rounded,
                            gradient: const [Color(0xFFA855F7), Color(0xFF6366F1)],
                            label: 'Giao diện',
                            expanded: _themeExpanded,
                            onToggle: () => setState(() {
                              _themeExpanded = !_themeExpanded;
                              if (_themeExpanded) _helpExpanded = false;
                            }),
                            children: [
                              _SetSubChoice(
                                label: 'Sáng',
                                selected: widget.state.isLightMode,
                                onTap: () => widget.state.setLightMode(true),
                              ),
                              _SetSubChoice(
                                label: 'Tối',
                                selected: !widget.state.isLightMode,
                                onTap: () => widget.state.setLightMode(false),
                              ),
                            ],
                          ),

                          _SetMenuRow(
                            icon: Icons.account_balance_wallet_rounded,
                            gradient: const [Color(0xFFFBBF24), Color(0xFFD97706)],
                            label: 'Quản lý gói thuê bao',
                            badge: widget.state.userTier,
                            onTap: (_) => _navPush(_SubscriptionScreen(state: widget.state)),
                          ),
                          _SetMenuRow(
                            icon: Icons.menu_book_rounded,
                            gradient: const [Color(0xFFFACC15), Color(0xFFF59E0B)],
                            label: 'NotebookLM',
                            onTap: (_) => _navPush(_NotebookLmScreen(state: widget.state)),
                          ),
                          _SetMenuRow(
                            icon: Icons.system_update_alt_rounded,
                            gradient: const [Color(0xFF22D3EE), Color(0xFF3B82F6)],
                            label: 'Cập nhật ứng dụng',
                            badge: 'V257',
                            onTap: (_) => _navPush(const _AppUpdateScreen()),
                          ),
                          _SetMenuRow(
                            icon: Icons.feedback_outlined,
                            gradient: const [Color(0xFFC084FC), Color(0xFF7C3AED)],
                            label: 'Gửi ý kiến phản hồi',
                            onTap: (_) => _navPush(_FeedbackScreen(state: widget.state)),
                          ),

                          // 11. Trợ giúp (Accordion bung mượt tại chỗ)
                          _SetAccordionRow(
                            icon: Icons.help_outline_rounded,
                            gradient: const [Color(0xFF4ADE80), Color(0xFF16A34A)],
                            label: 'Trợ giúp',
                            expanded: _helpExpanded,
                            onToggle: () => setState(() {
                              _helpExpanded = !_helpExpanded;
                              if (_helpExpanded) _themeExpanded = false;
                            }),
                            children: [
                              _SetSubChoice(
                                label: 'Trung tâm trợ giúp',
                                selected: false,
                                onTap: () => _navPush(const _HelpFaqScreen()),
                              ),
                              _SetSubChoice(
                                label: 'Quyền riêng tư',
                                selected: false,
                                onTap: () => _navPush(_PrivacyScreen(state: widget.state)),
                              ),
                            ],
                          ),

                          Divider(height: 10, thickness: 0.6, color: p.divider),

                          // Bộ 3 thẻ tiện ích Thời tiết • Lịch • Đồng hồ (#u-loc) chuẩn V257
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _MiniUtilityPill(
                                    icon: Icons.wb_sunny_rounded,
                                    color: const Color(0xFFFBBF24),
                                    title: 'Thời tiết',
                                    sub: 'TP.HCM',
                                    onTap: () => _navPush(
                                        const UtilitiesAppsScreen(initialTab: 0)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _MiniUtilityPill(
                                    icon: Icons.calendar_month_rounded,
                                    color: const Color(0xFFEF4444),
                                    title: 'Lịch',
                                    sub: dateStr,
                                    onTap: () => _navPush(
                                        const UtilitiesAppsScreen(initialTab: 1)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _MiniUtilityPill(
                                    icon: Icons.access_time_filled_rounded,
                                    color: const Color(0xFF38BDF8),
                                    title: 'Đồng hồ',
                                    sub: timeStr,
                                    onTap: () => _navPush(
                                        const UtilitiesAppsScreen(initialTab: 2)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SetMenuRow extends StatelessWidget {
  final IconData icon;
  final List<Color> gradient;
  final String label;
  final String? badge;
  final void Function(Offset) onTap;

  const _SetMenuRow({
    required this.icon,
    required this.gradient,
    required this.label,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return SpringTap(
      pressedScale: 0.97,
      onTapWithOrigin: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10.5),
        child: Row(
          children: [
            TngIconBadge3D(icon: icon, gradient: gradient, size: 25, iconSize: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: p.textMain,
                  fontSize: 14.2,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: p.userBubble,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.userBubbleBorder),
                ),
                child: Text(
                  badge!,
                  style: TextStyle(
                    color: p.accent,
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

class _SetAccordionRow extends StatelessWidget {
  final IconData icon;
  final List<Color> gradient;
  final String label;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  const _SetAccordionRow({
    required this.icon,
    required this.gradient,
    required this.label,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      margin: EdgeInsets.symmetric(horizontal: expanded ? 6 : 0, vertical: expanded ? 2 : 0),
      decoration: BoxDecoration(
        color: expanded ? p.innerCard : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: expanded ? Border.all(color: p.glassBorder) : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpringTap(
            pressedScale: 0.97,
            onTap: onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: expanded ? 10 : 14, vertical: 10.5),
              child: Row(
                children: [
                  TngIconBadge3D(
                      icon: icon, gradient: gradient, size: 25, iconSize: 14),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: p.textMain,
                        fontSize: 14.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.25 : 0.0,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    child: Icon(Icons.chevron_right_rounded,
                        size: 20, color: expanded ? p.accent : p.textSub),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Divider(height: 1, color: p.divider),
                ...children,
              ],
            ),
            crossFadeState:
                expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 260),
          ),
        ],
      ),
    );
  }
}

class _SetSubChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SetSubChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return SpringTap(
      pressedScale: 0.97,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(46, 10, 14, 10),
        color: selected ? p.userBubble : Colors.transparent,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? p.accent : p.textMain,
                  fontSize: 13.8,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, size: 17, color: p.accent),
          ],
        ),
      ),
    );
  }
}

class _MiniUtilityPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String sub;
  final VoidCallback onTap;

  const _MiniUtilityPill({
    required this.icon,
    required this.color,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return SpringTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: p.innerCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.glassBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textMain,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textSub, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Giữ tương thích với SettingsHubScreen nếu cần gọi dạng trang đầy đủ
class SettingsHubScreen extends StatelessWidget {
  final AppState state;
  const SettingsHubScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return _PrivacyScreen(state: state);
  }
}

class _ActivityScreen extends StatelessWidget {
  final AppState state;
  const _ActivityScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Scaffold(
          backgroundColor: p.bgBottom,
          body: TngAmbientStage(
            view: TngViewType.home,
            child: SafeArea(
              child: Column(
                children: [
                  _SubPageHeader(title: 'Hoạt động của tôi'),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.activityLogs.length,
                      itemBuilder: (_, idx) {
                        final item = state.activityLogs[idx];
                        final isCur = item['type'] == 'current';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: LiquidGlassBox(
                            borderRadius: 20,
                            blur: 14,
                            padding: const EdgeInsets.all(16),
                            border: isCur
                                ? Border.all(color: p.userBubbleBorder, width: 1.2)
                                : null,
                            child: Row(
                              children: [
                                TngIconBadge3D(
                                  icon: isCur
                                      ? Icons.verified_user_rounded
                                      : Icons.history_rounded,
                                  gradient: isCur
                                      ? const [Color(0xFF34D399), Color(0xFF059669)]
                                      : const [Color(0xFF60A5FA), Color(0xFF3B82F6)],
                                  size: 36,
                                  iconSize: 19,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['title'] ?? '',
                                        style: TextStyle(
                                          color: p.textMain,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item['detail'] ?? '',
                                        style: TextStyle(
                                            color: p.textSub, fontSize: 13),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item['time'] ?? '',
                                        style: TextStyle(
                                            color: p.accent, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ImportMemoryScreen extends StatefulWidget {
  final AppState state;
  const _ImportMemoryScreen({required this.state});

  @override
  State<_ImportMemoryScreen> createState() => _ImportMemoryScreenState();
}

class _ImportMemoryScreenState extends State<_ImportMemoryScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return Scaffold(
      backgroundColor: p.bgBottom,
      body: TngAmbientStage(
        view: TngViewType.home,
        child: SafeArea(
          child: Column(
            children: [
              const _SubPageHeader(title: 'Nhập bộ nhớ hệ thống'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    LiquidGlassBox(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dán thông tin hoặc sở thích để TNG AI ghi nhớ',
                            style: TextStyle(
                              color: p.textMain,
                              fontWeight: FontWeight.w600,
                              fontSize: 15.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Dữ liệu này được lưu cục bộ riêng cho tài khoản ID ${widget.state.activeAccount.id}.',
                            style: TextStyle(color: p.textSub, fontSize: 13),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _ctrl,
                            maxLines: 6,
                            style: TextStyle(color: p.textMain, fontSize: 14.5),
                            decoration: InputDecoration(
                              hintText:
                                  'VD: Tôi là sinh viên Kỹ thuật máy tính, thích câu trả lời có cấu trúc rõ ràng...',
                              hintStyle: TextStyle(color: p.textSub),
                              filled: true,
                              fillColor: p.innerCard,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: p.glassBorder),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: p.accent,
                                foregroundColor:
                                    p.isLight ? Colors.white : Colors.black,
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () async {
                                final txt = _ctrl.text.trim();
                                if (txt.isEmpty) return;
                                final merged = widget.state.customInstruction.isEmpty
                                    ? txt
                                    : '${widget.state.customInstruction}\n$txt';
                                await widget.state.setCustomInstruction(merged);
                                if (context.mounted) {
                                  showTngToast(context, 'Đã nhập bộ nhớ vào TNG AI');
                                  Navigator.pop(context);
                                }
                              },
                              child: const Text(
                                'Nhập bộ nhớ ngay',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PublicLinksScreen extends StatelessWidget {
  final AppState state;
  const _PublicLinksScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Scaffold(
          backgroundColor: p.bgBottom,
          body: TngAmbientStage(
            view: TngViewType.home,
            child: SafeArea(
              child: Column(
                children: [
                  const _SubPageHeader(title: 'Liên kết công khai'),
                  Expanded(
                    child: state.publicLinks.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: LiquidGlassBox(
                                borderRadius: 24,
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const TngIconBadge3D(
                                      icon: Icons.link_rounded,
                                      gradient: [
                                        Color(0xFF34D399),
                                        Color(0xFF059669)
                                      ],
                                      size: 52,
                                      iconSize: 28,
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      'Chưa có đường liên kết công khai nào',
                                      style: TextStyle(
                                        color: p.textMain,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Chọn menu 3 chấm ở một cuộc trò chuyện và nhấn "Chia sẻ cuộc trò chuyện" để tạo liên kết.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: p.textSub, fontSize: 13.5),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: state.publicLinks.length,
                            itemBuilder: (_, idx) {
                              final item = state.publicLinks[idx];
                              final url = item['url'] ?? '';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: LiquidGlassBox(
                                  borderRadius: 20,
                                  padding: const EdgeInsets.all(15),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item['title'] ?? 'Cuộc trò chuyện',
                                              style: TextStyle(
                                                color: p.textMain,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              url,
                                              style: TextStyle(
                                                  color: p.accent, fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.copy_rounded,
                                            color: p.accent, size: 19),
                                        onPressed: () {
                                          Clipboard.setData(
                                              ClipboardData(text: url));
                                          showTngToast(
                                              context, 'Đã sao chép liên kết');
                                        },
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.delete_outline_rounded,
                                            color: p.danger, size: 20),
                                        onPressed: () =>
                                            state.removePublicLink(url),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NotebookLmScreen extends StatelessWidget {
  final AppState state;
  const _NotebookLmScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return Scaffold(
      backgroundColor: p.bgBottom,
      body: TngAmbientStage(
        view: TngViewType.notes,
        child: SafeArea(
          child: Column(
            children: [
              const _SubPageHeader(title: 'NotebookLM'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    LiquidGlassBox(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          const TngIconBadge3D(
                            icon: Icons.menu_book_rounded,
                            gradient: [Color(0xFFFACC15), Color(0xFFF59E0B)],
                            size: 56,
                            iconSize: 30,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'TNG NotebookLM',
                            style: TextStyle(
                              color: p.textMain,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tổng hợp tài liệu, ghi chú học tập và biến ghi chú thành dàn ý ôn tập thông minh với TNG AI.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: p.textSub, fontSize: 14, height: 1.5),
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: p.accent,
                                foregroundColor:
                                    p.isLight ? Colors.white : Colors.black,
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                openTngNoteEditor(context, state);
                              },
                              child: const Text(
                                'Tạo sổ ghi chú mới',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppUpdateScreen extends StatefulWidget {
  const _AppUpdateScreen();

  @override
  State<_AppUpdateScreen> createState() => _AppUpdateScreenState();
}

class _AppUpdateScreenState extends State<_AppUpdateScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;
  bool _scanning = true;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        _spin.stop();
        setState(() => _scanning = false);
      }
    });
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return Scaffold(
      backgroundColor: p.bgBottom,
      body: TngAmbientStage(
        view: TngViewType.home,
        child: SafeArea(
          child: Column(
            children: [
              const _SubPageHeader(title: 'Cập nhật ứng dụng'),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: LiquidGlassBox(
                      borderRadius: 28,
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RotationTransition(
                            turns: _spin,
                            child: Container(
                              width: 78,
                              height: 78,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: TngPalette.aiGradient,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF4285F4)
                                        .withValues(alpha: 0.45),
                                    blurRadius: 22,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                _scanning
                                    ? Icons.radar_rounded
                                    : Icons.verified_rounded,
                                color: Colors.white,
                                size: 38,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            _scanning
                                ? 'Đang kiểm tra bản cập nhật...'
                                : 'TNG AI 1.0 đã ở phiên bản mới nhất',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.textMain,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Phiên bản 1.0.257 (Flutter GPU Liquid Glass)\nTối ưu 120fps & đồng bộ kính trong suốt menu 3 chấm.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: p.textSub, fontSize: 13.5, height: 1.5),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: p.accent,
                                foregroundColor:
                                    p.isLight ? Colors.white : Colors.black,
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () {
                                setState(() => _scanning = true);
                                _spin.repeat();
                                Future.delayed(
                                    const Duration(milliseconds: 1400), () {
                                  if (mounted) {
                                    _spin.stop();
                                    setState(() => _scanning = false);
                                    showTngToast(
                                        context, 'Bạn đang dùng bản mới nhất V257');
                                  }
                                });
                              },
                              child: const Text('Kiểm tra lại',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedbackScreen extends StatefulWidget {
  final AppState state;
  const _FeedbackScreen({required this.state});

  @override
  State<_FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<_FeedbackScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return Scaffold(
      backgroundColor: p.bgBottom,
      body: TngAmbientStage(
        view: TngViewType.home,
        child: SafeArea(
          child: Column(
            children: [
              const _SubPageHeader(title: 'Gửi ý kiến phản hồi'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    LiquidGlassBox(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chia sẻ góp ý giúp TNG AI tốt hơn',
                            style: TextStyle(
                              color: p.textMain,
                              fontWeight: FontWeight.w600,
                              fontSize: 15.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _ctrl,
                            maxLines: 6,
                            style: TextStyle(color: p.textMain, fontSize: 14.5),
                            decoration: InputDecoration(
                              hintText: 'Nhập ý kiến hoặc mô tả lỗi bạn gặp phải...',
                              hintStyle: TextStyle(color: p.textSub),
                              filled: true,
                              fillColor: p.innerCard,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: p.glassBorder),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: p.accent,
                                foregroundColor:
                                    p.isLight ? Colors.white : Colors.black,
                                shape: const StadiumBorder(),
                              ),
                              onPressed: () {
                                if (_ctrl.text.trim().isEmpty) return;
                                widget.state.logActivity(
                                    'Đã gửi phản hồi', _ctrl.text.trim());
                                showTngToast(
                                    context, 'Cảm ơn bạn đã gửi ý kiến phản hồi!');
                                Navigator.pop(context);
                              },
                              child: const Text('Gửi phản hồi',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpFaqScreen extends StatelessWidget {
  const _HelpFaqScreen();

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    const faqs = [
      (
        'Làm sao đổi giữa chế độ Nhanh, Tư duy và Pro?',
        'Nhấn trực tiếp vào nút chọn chế độ (ví dụ Pro ⌄) ngay bên phải thanh nhập câu hỏi.'
      ),
      (
        'Các menu 3 chấm nằm ở đâu?',
        'Nhấn nút 3 chấm (⋮) trên từng mục Lịch sử trò chuyện, Sổ ghi chú, dưới mỗi câu trả lời AI hoặc trong Hành động đã lên lịch.'
      ),
      (
        'Dữ liệu tài khoản có lưu tách biệt không?',
        'Có. Mỗi tài khoản 6 số đều có lịch sử chat, sổ ghi chú, hòm thư và lịch trình riêng lưu ngay trên máy.'
      ),
      (
        'Mở Thời tiết, Lịch và Đồng hồ ở đâu?',
        'Mở thanh bên → Cài đặt và trợ giúp → chọn thẻ Thời tiết, Lịch hoặc Đồng hồ ở cuối bảng.'
      ),
    ];

    return Scaffold(
      backgroundColor: p.bgBottom,
      body: TngAmbientStage(
        view: TngViewType.home,
        child: SafeArea(
          child: Column(
            children: [
              const _SubPageHeader(title: 'Trung tâm trợ giúp'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final (q, a) in faqs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LiquidGlassBox(
                          borderRadius: 20,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                q,
                                style: TextStyle(
                                  color: p.accent,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                a,
                                style: TextStyle(
                                  color: p.textMain,
                                  fontSize: 13.8,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubscriptionScreen extends StatelessWidget {
  final AppState state;
  const _SubscriptionScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    final plans = [
      (
        'Basic',
        '0 ₫ / tháng',
        const [
          'Trò chuyện không giới hạn với TNG 1.0 Nhanh',
          'Sổ ghi chú & Thư viện cục bộ',
          'Thời tiết, Lịch, Đồng hồ tích hợp',
        ],
        const Color(0xFF64748B),
      ),
      (
        'Plus',
        '199.000 ₫ / tháng',
        const [
          'Mở khóa TNG 1.0 Tư duy & Pro tốc độ cao',
          'Tạo hình ảnh AI chất lượng cao',
          'Deep Research tóm tắt tài liệu chuyên sâu',
        ],
        const Color(0xFF3B82F6),
      ),
      (
        'Pro',
        '499.000 ₫ / tháng',
        const [
          'Ngữ cảnh siêu dài xử lý dự án & mã nguồn lớn',
          'Ưu tiên phản hồi tức thì mọi khung giờ',
          'Toàn bộ công cụ Canvas, Báo cáo & Học tập',
        ],
        const Color(0xFF8B5CF6),
      ),
      (
        'Ultra',
        '1.290.000 ₫ / tháng',
        const [
          'Đỉnh cao TNG AI 1.0 Ultra & Deep Think',
          'Truy cập sớm toàn bộ tính năng thử nghiệm Labs',
          'Hỗ trợ trợ lý cá nhân toàn diện không giới hạn',
        ],
        const Color(0xFFF59E0B),
      ),
    ];

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Scaffold(
          backgroundColor: p.bgBottom,
          body: TngAmbientStage(
            view: TngViewType.home,
            child: SafeArea(
              child: Column(
                children: [
                  const _SubPageHeader(title: 'Quản lý gói thuê bao'),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final (name, price, perks, col) in plans)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: LiquidGlassBox(
                              borderRadius: 24,
                              padding: const EdgeInsets.all(18),
                              border: state.userTier == name
                                  ? Border.all(color: col, width: 1.8)
                                  : null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'TNG AI $name',
                                        style: TextStyle(
                                          color: p.textMain,
                                          fontSize: 19,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (state.userTier == name)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: col.withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                          child: Text(
                                            'Đang dùng',
                                            style: TextStyle(
                                              color: col,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    price,
                                    style: TextStyle(
                                      color: col,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  for (final perk in perks)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Icon(Icons.check_circle_rounded,
                                              size: 16, color: col),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              perk,
                                              style: TextStyle(
                                                color: p.textMain,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 42,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: state.userTier == name
                                            ? p.innerCard
                                            : col,
                                        foregroundColor: state.userTier == name
                                            ? p.textSub
                                            : Colors.white,
                                        shape: const StadiumBorder(),
                                      ),
                                      onPressed: state.userTier == name
                                          ? null
                                          : () async {
                                              await state.setUserTier(name);
                                              if (context.mounted) {
                                                showTngToast(context,
                                                    'Đã kích hoạt gói TNG AI $name');
                                              }
                                            },
                                      child: Text(
                                        state.userTier == name
                                            ? 'Gói hiện tại'
                                            : 'Chọn gói $name',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PrivacyScreen extends StatelessWidget {
  final AppState state;
  const _PrivacyScreen({required this.state});

  @override
  Widget build(BuildContext context) {
    const options = ['Luôn cho phép', 'Khi dùng ứng dụng', 'Hỏi mỗi lần', 'Từ chối'];
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        final entries = state.privacyPerms.entries.toList();
        return Scaffold(
          backgroundColor: p.bgBottom,
          body: TngAmbientStage(
            view: TngViewType.home,
            child: SafeArea(
              child: Column(
                children: [
                  const _SubPageHeader(title: 'Quyền riêng tư'),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        LiquidGlassBox(
                          borderRadius: 22,
                          child: Column(
                            children: [
                              for (int i = 0; i < entries.length; i++) ...[
                                SpringTap(
                                  pressedScale: 0.98,
                                  onTapWithOrigin: (pos) {
                                    final key = entries[i].key;
                                    showAnchoredGlassMenu(
                                      context: context,
                                      origin: pos,
                                      width: 230,
                                      actions: [
                                        for (final opt in options)
                                          TngMenuAction(
                                            icon: entries[i].value == opt
                                                ? Icons.check_circle_rounded
                                                : Icons.radio_button_unchecked,
                                            label: opt,
                                            onTap: () {
                                              state.setPrivacyPerm(key, opt);
                                              showTngToast(
                                                  context, '$key: $opt');
                                            },
                                          ),
                                      ],
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 15),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            entries[i].key,
                                            style: TextStyle(
                                              color: p.textMain,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          entries[i].value,
                                          style: TextStyle(
                                            color: p.accent,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Icon(Icons.chevron_right_rounded,
                                            size: 19, color: p.textSub),
                                      ],
                                    ),
                                  ),
                                ),
                                if (i < entries.length - 1)
                                  Divider(height: 1, color: p.divider),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoutinesScreen extends StatelessWidget {
  final AppState state;
  const _RoutinesScreen({required this.state});

  void _openRoutineEditor(BuildContext context,
      {ScheduledRoutine? edit, Offset? origin}) {
    final nameCtrl = TextEditingController(text: edit?.name ?? '');
    String repeat = edit?.repeat ?? 'Hằng ngày';
    final timeCtrl = TextEditingController(text: edit?.timeStr ?? '08:00');
    const repeats = ['Hằng ngày', 'Thứ 2 - Thứ 6', 'Cuối tuần', 'Một lần'];

    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final p = TngPalette.of(ctx);
          return LiquidGlassBox(
            borderRadius: 26,
            translucentPopover: true,
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    edit == null ? 'Thêm hành động đã lên lịch' : 'Chỉnh sửa hành động',
                    style: TextStyle(
                      color: p.textMain,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: nameCtrl,
                    style: TextStyle(color: p.textMain),
                    decoration: InputDecoration(
                      labelText: 'Nội dung hành động',
                      labelStyle: TextStyle(color: p.textSub),
                      filled: true,
                      fillColor: p.innerCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: timeCtrl,
                    style: TextStyle(color: p.textMain),
                    decoration: InputDecoration(
                      labelText: 'Giờ thực hiện (VD: 08:00)',
                      labelStyle: TextStyle(color: p.textSub),
                      filled: true,
                      fillColor: p.innerCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final rp in repeats)
                        SpringTap(
                          onTap: () => setS(() => repeat = rp),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: repeat == rp ? p.userBubble : p.innerCard,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: repeat == rp
                                    ? p.userBubbleBorder
                                    : p.glassBorder,
                              ),
                            ),
                            child: Text(
                              rp,
                              style: TextStyle(
                                color: repeat == rp ? p.accent : p.textSub,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text('Hủy', style: TextStyle(color: p.textSub)),
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.accent,
                            foregroundColor:
                                p.isLight ? Colors.white : Colors.black,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () async {
                            if (nameCtrl.text.trim().isEmpty) return;
                            if (edit == null) {
                              await state.addRoutine(
                                  nameCtrl.text, repeat, timeCtrl.text.trim());
                            } else {
                              await state.updateRoutine(edit.id, nameCtrl.text,
                                  repeat, timeCtrl.text.trim());
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Lưu'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Menu 3 chấm trong suốt (#tng-hd-menu-overlay-v37) chuẩn PC
  void _openRoutine3DotMenu(
      BuildContext context, ScheduledRoutine r, Offset origin) {
    showAnchoredGlassMenu(
      context: context,
      origin: origin,
      width: 215,
      actions: [
        TngMenuAction(
          icon: Icons.edit_outlined,
          label: 'Chỉnh sửa',
          onTap: () => _openRoutineEditor(context, edit: r, origin: origin),
        ),
        TngMenuAction(
          icon: r.enabled
              ? Icons.pause_circle_outline_rounded
              : Icons.play_circle_outline_rounded,
          label: r.enabled ? 'Tạm dừng' : 'Kích hoạt',
          onTap: () => state.toggleRoutine(r.id),
        ),
        TngMenuAction(
          icon: Icons.delete_outline_rounded,
          label: 'Xoá',
          isDanger: true,
          onTap: () {
            state.deleteRoutine(r.id);
            showTngToast(context, 'Đã xóa hành động');
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Scaffold(
          backgroundColor: p.bgBottom,
          body: TngAmbientStage(
            view: TngViewType.home,
            child: SafeArea(
              child: Column(
                children: [
                  _SubPageHeader(
                    title: 'Hành động đã lên lịch',
                    trailing: SpringTap(
                      onTapWithOrigin: (pos) =>
                          _openRoutineEditor(context, origin: pos),
                      child: LiquidPillBox(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded, size: 17, color: p.accent),
                            const SizedBox(width: 4),
                            Text('Thêm',
                                style: TextStyle(
                                    color: p.accent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: state.routines.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: LiquidGlassBox(
                                borderRadius: 24,
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const TngIconBadge3D(
                                      icon: Icons.event_repeat_rounded,
                                      gradient: [
                                        Color(0xFFF59E0B),
                                        Color(0xFFEF4444)
                                      ],
                                      size: 52,
                                      iconSize: 28,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Chưa có hành động nào',
                                      style: TextStyle(
                                        color: p.textMain,
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Tạo lịch nhắc học tập, tổng hợp tin tức hoặc việc làm hằng ngày.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: p.textSub, fontSize: 13.5),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: state.routines.length,
                            itemBuilder: (_, idx) {
                              final r = state.routines[idx];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: LiquidGlassBox(
                                  borderRadius: 20,
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 14, 10, 14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              r.name,
                                              style: TextStyle(
                                                color: r.enabled
                                                    ? p.textMain
                                                    : p.textSub,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${r.repeat} • ${r.timeStr}',
                                              style: TextStyle(
                                                color: p.accent,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Switch(
                                        value: r.enabled,
                                        activeColor: p.accent,
                                        onChanged: (_) =>
                                            state.toggleRoutine(r.id),
                                      ),
                                      SpringTap(
                                        onTapWithOrigin: (pos) =>
                                            _openRoutine3DotMenu(
                                                context, r, pos),
                                        child: Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Icon(Icons.more_vert_rounded,
                                              size: 20, color: p.textSub),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SubPageHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const _SubPageHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      child: Row(
        children: [
          SpringTap(
            onTap: () => Navigator.pop(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back_ios_new_rounded,
                      size: 16, color: p.accent),
                  const SizedBox(width: 4),
                  Text('Trở lại',
                      style: TextStyle(
                          color: p.accent,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textMain,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          trailing ?? const SizedBox(width: 68),
        ],
      ),
    );
  }
}

/// Bảng tài khoản nhanh (#acc-modal) chuẩn 1:1 V257
void showAccountQuickModal(
  BuildContext context,
  AppState state,
  Offset origin,
) {
  showIosMorphDialog(
    context: context,
    origin: origin,
    builder: (ctx) => _AccountQuickModalBody(state: state, rootContext: context),
  );
}

class _AccountQuickModalBody extends StatefulWidget {
  final AppState state;
  final BuildContext rootContext;
  const _AccountQuickModalBody({
    required this.state,
    required this.rootContext,
  });

  @override
  State<_AccountQuickModalBody> createState() => _AccountQuickModalBodyState();
}

class _AccountQuickModalBodyState extends State<_AccountQuickModalBody> {
  bool _expanded = false;

  void _openAddAccount(Offset origin) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (aCtx) {
        final p = TngPalette.of(aCtx);
        return LiquidGlassBox(
          borderRadius: 26,
          translucentPopover: true,
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Thêm tài khoản khác',
                  style: TextStyle(
                      color: p.textMain,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  style: TextStyle(color: p.textMain),
                  decoration: InputDecoration(
                    hintText: 'Tên hiển thị',
                    hintStyle: TextStyle(color: p.textSub),
                    filled: true,
                    fillColor: p.innerCard,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  style: TextStyle(color: p.textMain),
                  decoration: InputDecoration(
                    hintText: 'Email (VD: name@tngai.pro)',
                    hintStyle: TextStyle(color: p.textSub),
                    filled: true,
                    fillColor: p.innerCard,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(aCtx),
                        child: Text('Hủy', style: TextStyle(color: p.textSub)),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.accent,
                          foregroundColor:
                              p.isLight ? Colors.white : Colors.black,
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () async {
                          await widget.state
                              .addAccount(nameCtrl.text, emailCtrl.text);
                          if (aCtx.mounted) Navigator.pop(aCtx);
                        },
                        child: const Text('Thêm'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (ctx, _) {
        final p = TngPalette.of(ctx);
        final acc = widget.state.activeAccount;
        final initial = acc.name.isNotEmpty ? acc.name[0].toUpperCase() : 'K';
        final others = widget.state.accounts.where((a) => !a.active).toList();

        return LiquidGlassBox(
          borderRadius: 28,
          translucentPopover: true,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: SizedBox(
            width: 356,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 28),
                      Expanded(
                        child: Text(
                          acc.email,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.textMain,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SpringTap(
                        onTap: () => Navigator.pop(ctx),
                        child: Icon(Icons.close_rounded,
                            size: 20, color: p.textSub),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SpringTap(
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        widget.rootContext,
                        MaterialPageRoute(
                          builder: (_) =>
                              AccountManageScreen(state: widget.state),
                        ),
                      );
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(acc.colorValue),
                            image: acc.avatarPath != null &&
                                    File(acc.avatarPath!).existsSync()
                                ? DecorationImage(
                                    image: FileImage(File(acc.avatarPath!)),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: acc.avatarPath == null
                              ? Text(
                                  initial,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.surface,
                              border: Border.all(color: p.glassBorder),
                            ),
                            child: Icon(Icons.camera_alt_rounded,
                                size: 14, color: p.textMain),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Chào ${acc.name}!',
                    style: TextStyle(
                      color: p.textMain,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: ${acc.id} • Gói ${widget.state.userTier}',
                    style: TextStyle(color: p.textSub, fontSize: 12.5),
                  ),
                  const SizedBox(height: 14),
                  SpringTap(
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        widget.rootContext,
                        MaterialPageRoute(
                          builder: (_) =>
                              AccountManageScreen(state: widget.state),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.glassBorder, width: 1.1),
                        color: p.innerCard,
                      ),
                      child: Text(
                        'Quản lý Tài khoản TNG AI của bạn',
                        style: TextStyle(
                          color: p.textMain,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Khối gập/mở Hiện tài khoản khác (#acc-wrap-container)
                  Container(
                    decoration: BoxDecoration(
                      color: p.innerCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: p.glassBorder),
                    ),
                    child: Column(
                      children: [
                        SpringTap(
                          pressedScale: 0.98,
                          onTap: () => setState(() => _expanded = !_expanded),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 13),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _expanded
                                        ? 'Ẩn bớt tài khoản'
                                        : 'Hiện thêm tài khoản',
                                    style: TextStyle(
                                      color: p.textMain,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                AnimatedRotation(
                                  turns: _expanded ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 280),
                                  child: Icon(Icons.keyboard_arrow_down_rounded,
                                      color: p.textSub),
                                ),
                              ],
                            ),
                          ),
                        ),
                        AnimatedCrossFade(
                          firstChild: const SizedBox.shrink(),
                          secondChild: Column(
                            children: [
                              Divider(height: 1, color: p.divider),
                              for (final o in others)
                                ListTile(
                                  dense: true,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: Color(o.colorValue),
                                    child: Text(
                                      o.name.isNotEmpty
                                          ? o.name[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 13),
                                    ),
                                  ),
                                  title: Text(o.name,
                                      style: TextStyle(
                                          color: p.textMain,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600)),
                                  subtitle: Text(o.email,
                                      style: TextStyle(
                                          color: p.textSub, fontSize: 11.5)),
                                  trailing: IconButton(
                                    icon: Icon(Icons.delete_outline_rounded,
                                        size: 18, color: p.danger),
                                    onPressed: () =>
                                        widget.state.deleteAccount(o.id),
                                  ),
                                  onTap: () => widget.state.switchAccount(o.id),
                                ),
                              SpringTap(
                                onTapWithOrigin: _openAddAccount,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  child: Row(
                                    children: [
                                      Icon(Icons.person_add_alt_1_rounded,
                                          size: 19, color: p.accent),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Thêm tài khoản khác',
                                        style: TextStyle(
                                          color: p.textMain,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SpringTap(
                                onTap: () async {
                                  await widget.state.logoutToGuest();
                                  if (ctx.mounted) Navigator.pop(ctx);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  child: Row(
                                    children: [
                                      Icon(Icons.logout_rounded,
                                          size: 19, color: p.danger),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Đăng xuất về tài khoản Khách',
                                        style: TextStyle(
                                          color: p.danger,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          crossFadeState: _expanded
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          duration: const Duration(milliseconds: 280),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  Divider(height: 1, color: p.divider),
                  const SizedBox(height: 10),
                  Text(
                    'Chính sách quyền riêng tư • Điều khoản dịch vụ',
                    style: TextStyle(color: p.textSub, fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
