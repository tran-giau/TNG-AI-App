import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/tng_models.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';
import 'mailbox_and_notif_sheets.dart';
import 'notes_and_library_screen.dart';
import 'settings_screens.dart';
import 'utilities_apps_screen.dart';

class TngSidebarDrawer extends StatelessWidget {
  final AppState state;
  final VoidCallback onSearchTap;

  const TngSidebarDrawer({
    super.key,
    required this.state,
    required this.onSearchTap,
  });

  void _showSessionActions(BuildContext context, ChatSession s, Offset origin) {
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 22,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(
            width: 240,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.push_pin_outlined, color: p.accent),
                  title: Text(s.pinned ? 'Bỏ ghim' : 'Ghim cuộc trò chuyện',
                      style: TextStyle(color: p.textMain, fontSize: 14.5)),
                  onTap: () {
                    Navigator.pop(ctx);
                    state.togglePinSession(s.id);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.edit_outlined, color: p.textMain),
                  title: Text('Đổi tên',
                      style: TextStyle(color: p.textMain, fontSize: 14.5)),
                  onTap: () {
                    Navigator.pop(ctx);
                    final c = TextEditingController(text: s.title);
                    showIosMorphDialog(
                      context: context,
                      origin: origin,
                      builder: (rCtx) {
                        final p2 = TngPalette.of(rCtx);
                        return LiquidGlassBox(
                          borderRadius: 24,
                          padding: const EdgeInsets.all(20),
                          child: SizedBox(
                            width: 310,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Đổi tên cuộc trò chuyện',
                                    style: TextStyle(
                                        color: p2.textMain,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16)),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: c,
                                  autofocus: true,
                                  style: TextStyle(color: p2.textMain),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: p2.innerCard,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextButton(
                                        onPressed: () => Navigator.pop(rCtx),
                                        child: Text('Hủy',
                                            style:
                                                TextStyle(color: p2.textSub)),
                                      ),
                                    ),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          state.renameSession(s.id, c.text);
                                          Navigator.pop(rCtx);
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
                  },
                ),
                ListTile(
                  leading: Icon(Icons.delete_outline_rounded, color: p.danger),
                  title: Text('Xóa',
                      style: TextStyle(color: p.danger, fontSize: 14.5)),
                  onTap: () {
                    Navigator.pop(ctx);
                    state.deleteSession(s.id);
                  },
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
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Drawer(
          width: 295,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                decoration: BoxDecoration(
                  color: p.isLight
                      ? const Color(0xD8F5F8FD)
                      : const Color(0xC811141F),
                  border: Border(right: BorderSide(color: p.glassBorder)),
                ),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                'assets/icon/app_icon.png',
                                width: 32,
                                height: 32,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'TNG AI 1.0',
                              style: TextStyle(
                                color: p.textMain,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.mail_outline_rounded,
                                      color: p.textMain),
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            MailboxScreen(state: state),
                                      ),
                                    );
                                  },
                                ),
                                if (state.unreadMailCount > 0)
                                  Positioned(
                                    right: 6,
                                    top: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF3B30),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        '${state.unreadMailCount}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _SbNavItem(
                        icon: Icons.edit_square,
                        label: 'Cuộc trò chuyện mới',
                        highlight: state.currentSessionId == null,
                        onTap: () {
                          state.startNewChat();
                          Navigator.pop(context);
                        },
                      ),
                      _SbNavItem(
                        icon: Icons.search_rounded,
                        label: 'Tìm kiếm lịch sử',
                        onTap: () {
                          Navigator.pop(context);
                          onSearchTap();
                        },
                      ),
                      _SbNavItem(
                        icon: Icons.photo_library_outlined,
                        label: 'Nội dung của tôi',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => MyLibraryScreen(state: state)),
                          );
                        },
                      ),
                      _SbNavItem(
                        icon: Icons.menu_book_outlined,
                        label: 'Sổ ghi chú (${state.notes.length})',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => NotesScreen(state: state)),
                          );
                        },
                      ),
                      _SbNavItem(
                        icon: Icons.widgets_outlined,
                        label: 'Thời tiết • Lịch • Đồng hồ',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const UtilitiesAppsScreen()),
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
                        child: Text(
                          'Gần đây',
                          style: TextStyle(
                            color: p.textSub,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: state.sessions.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 8),
                                child: Text(
                                  'Chưa có lịch sử trò chuyện',
                                  style: TextStyle(
                                      color: p.textSub, fontSize: 13),
                                ),
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                itemCount: state.sessions.length,
                                itemBuilder: (_, i) {
                                  final s = state.sessions[i];
                                  final active = s.id == state.currentSessionId;
                                  return SpringTap(
                                    pressedScale: 0.96,
                                    onTap: () {
                                      state.openSession(s.id);
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 4),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 9),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? p.userBubble
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            s.pinned
                                                ? Icons.push_pin_rounded
                                                : Icons.chat_bubble_outline_rounded,
                                            size: 16,
                                            color: active ? p.accent : p.textSub,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              s.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: active
                                                    ? p.accent
                                                    : p.textMain,
                                                fontSize: 14,
                                                fontWeight: active
                                                    ? FontWeight.w600
                                                    : FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          SpringTap(
                                            onTapWithOrigin: (pos) =>
                                                _showSessionActions(
                                                    context, s, pos),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Icon(
                                                Icons.more_horiz_rounded,
                                                size: 18,
                                                color: p.textSub,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      Divider(height: 1, color: p.divider),
                      _SbNavItem(
                        icon: Icons.settings_outlined,
                        label: 'Cài đặt & Trợ giúp',
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SettingsHubScreen(state: state),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SbNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;
  final VoidCallback onTap;

  const _SbNavItem({
    required this.icon,
    required this.label,
    this.highlight = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: SpringTap(
        pressedScale: 0.96,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: highlight ? p.userBubble : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: highlight ? p.accent : p.textMain),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: highlight ? p.accent : p.textMain,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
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
