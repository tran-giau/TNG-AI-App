import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tng_models.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';
import 'mailbox_and_notif_sheets.dart';
import 'notes_and_library_screen.dart';
import 'settings_screens.dart';

class TngSidebarDrawer extends StatefulWidget {
  final AppState state;
  final VoidCallback onSearchTap;
  final VoidCallback onLibraryTap;
  final VoidCallback onAllNotesTap;

  const TngSidebarDrawer({
    super.key,
    required this.state,
    required this.onSearchTap,
    required this.onLibraryTap,
    required this.onAllNotesTap,
  });

  @override
  State<TngSidebarDrawer> createState() => _TngSidebarDrawerState();
}

class _TngSidebarDrawerState extends State<TngSidebarDrawer> {
  bool _gearRotated = false;

  void _showSession3DotMenu(BuildContext context, ChatSession s, Offset origin) {
    showAnchoredGlassMenu(
      context: context,
      origin: origin,
      width: 248,
      actions: [
        TngMenuAction(
          icon: Icons.link_rounded,
          label: 'Chia sẻ cuộc trò chuyện',
          onTap: () async {
            final url = await widget.state.createPublicLink(s);
            await Clipboard.setData(ClipboardData(text: url));
            if (context.mounted) {
              showTngToast(context, 'Đã sao chép liên kết chia sẻ');
            }
          },
        ),
        TngMenuAction(
          icon: s.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          label: s.pinned ? 'Bỏ ghim' : 'Ghim',
          onTap: () => widget.state.togglePinSession(s.id),
        ),
        TngMenuAction(
          icon: Icons.edit_outlined,
          label: 'Đổi tên',
          onTap: () {
            final c = TextEditingController(text: s.title);
            showIosMorphDialog(
              context: context,
              origin: origin,
              builder: (rCtx) {
                final p2 = TngPalette.of(rCtx);
                return LiquidGlassBox(
                  borderRadius: 26,
                  translucentPopover: true,
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: 315,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Đổi tên cuộc trò chuyện',
                          style: TextStyle(
                            color: p2.textMain,
                            fontWeight: FontWeight.w600,
                            fontSize: 16.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: c,
                          autofocus: true,
                          style: TextStyle(color: p2.textMain),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: p2.innerCard,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: p2.glassBorder),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => Navigator.pop(rCtx),
                                child: Text('Hủy',
                                    style: TextStyle(color: p2.textSub)),
                              ),
                            ),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: p2.accent,
                                  foregroundColor:
                                      p2.isLight ? Colors.white : Colors.black,
                                  shape: const StadiumBorder(),
                                ),
                                onPressed: () {
                                  widget.state.renameSession(s.id, c.text);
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
        TngMenuAction(
          icon: Icons.delete_outline_rounded,
          label: 'Xoá',
          isDanger: true,
          onTap: () {
            widget.state.deleteSession(s.id);
            showTngToast(context, 'Đã xóa cuộc trò chuyện');
          },
        ),
      ],
    );
  }

  void _showNote3DotMenu(BuildContext context, NoteItem note, Offset origin) {
    showAnchoredGlassMenu(
      context: context,
      origin: origin,
      width: 230,
      actions: [
        TngMenuAction(
          icon: note.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          label: note.pinned ? 'Bỏ ghim' : 'Ghim / Bỏ ghim',
          onTap: () => widget.state.togglePinNote(note.id),
        ),
        TngMenuAction(
          icon: Icons.edit_outlined,
          label: 'Đổi tên',
          onTap: () {
            final c = TextEditingController(text: note.title);
            showIosMorphDialog(
              context: context,
              origin: origin,
              builder: (rCtx) {
                final p2 = TngPalette.of(rCtx);
                return LiquidGlassBox(
                  borderRadius: 26,
                  translucentPopover: true,
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: 315,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Đổi tên sổ ghi chú',
                          style: TextStyle(
                            color: p2.textMain,
                            fontWeight: FontWeight.w600,
                            fontSize: 16.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: c,
                          autofocus: true,
                          style: TextStyle(color: p2.textMain),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: p2.innerCard,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: p2.glassBorder),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextButton(
                                onPressed: () => Navigator.pop(rCtx),
                                child: Text('Hủy',
                                    style: TextStyle(color: p2.textSub)),
                              ),
                            ),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: p2.accent,
                                  foregroundColor:
                                      p2.isLight ? Colors.white : Colors.black,
                                  shape: const StadiumBorder(),
                                ),
                                onPressed: () {
                                  widget.state.renameNote(note.id, c.text);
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
        TngMenuAction(
          icon: Icons.delete_outline_rounded,
          label: 'Xoá',
          isDanger: true,
          onTap: () {
            widget.state.deleteNote(note.id);
            showTngToast(context, 'Đã xóa sổ ghi chú');
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        final topNotes = state.notes.take(3).toList();

        return Drawer(
          width: 288,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: p.isLight
                        ? const [Color(0xD4FFFFFF), Color(0xD8EAF2FC)]
                        : const [Color(0xB8111523), Color(0xCA0B0E18)],
                  ),
                  border: Border(right: BorderSide(color: p.glassBorder)),
                ),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Sidebar V257: nút tròn ≡ bên trái + nút tròn Hòm thư bên phải
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SpringTap(
                              onTap: () => Navigator.pop(context),
                              child: LiquidPillBox(
                                width: 44,
                                height: 44,
                                child: Icon(Icons.menu_rounded,
                                    color: p.textMain, size: 24),
                              ),
                            ),
                            SpringTap(
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MailboxScreen(state: state),
                                  ),
                                );
                              },
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  LiquidPillBox(
                                    width: 44,
                                    height: 44,
                                    child: Icon(Icons.mail_outline_rounded,
                                        color: p.textMain, size: 22),
                                  ),
                                  if (state.unreadMailCount > 0)
                                    Positioned(
                                      right: -1,
                                      top: -1,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFF3B30),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: p.isLight
                                                ? Colors.white
                                                : const Color(0xFF101422),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Text(
                                          '${state.unreadMailCount}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 3 mục điều hướng chính chuẩn V257
                      _SbNavItem(
                        icon: Icons.search_rounded,
                        gradient: const [Color(0xFF94A3B8), Color(0xFF64748B)],
                        label: 'Tìm kiếm',
                        active: state.currentView == TngViewType.search,
                        onTap: () {
                          Navigator.pop(context);
                          widget.onSearchTap();
                        },
                      ),
                      _SbNavItem(
                        icon: Icons.edit_square,
                        gradient: const [Color(0xFF60A5FA), Color(0xFF9B72CB)],
                        label: 'Cuộc trò chuyện mới',
                        active: state.currentView == TngViewType.home,
                        onTap: () {
                          state.startNewChat();
                          Navigator.pop(context);
                        },
                      ),
                      _SbNavItem(
                        icon: Icons.photo_library_rounded,
                        gradient: const [Color(0xFFA855F7), Color(0xFF3B82F6)],
                        label: 'Thư viện',
                        active: state.currentView == TngViewType.library,
                        onTap: () {
                          Navigator.pop(context);
                          widget.onLibraryTap();
                        },
                      ),

                      // Phần Sổ ghi chú (đúng vị trí & cấu trúc V257)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 16, 4),
                        child: Text(
                          'Sổ ghi chú',
                          style: TextStyle(
                            color: p.textSub,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _SbNavItem(
                        icon: Icons.note_add_rounded,
                        gradient: const [Color(0xFFFACC15), Color(0xFFF59E0B)],
                        label: 'Sổ ghi chú mới',
                        onTap: () {
                          Navigator.pop(context);
                          openTngNoteEditor(context, state);
                        },
                      ),
                      for (final note in topNotes)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 1.5),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.pop(context);
                              openTngNoteEditor(context, state, note: note);
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 7, 6, 7),
                              child: Row(
                                children: [
                                  Icon(
                                    note.pinned
                                        ? Icons.push_pin_rounded
                                        : Icons.description_outlined,
                                    size: 16,
                                    color:
                                        note.pinned ? p.accent : p.textSub,
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      note.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.textMain,
                                        fontSize: 13.8,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  SpringTap(
                                    onTapWithOrigin: (pos) =>
                                        _showNote3DotMenu(context, note, pos),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Icon(Icons.more_vert_rounded,
                                          size: 17, color: p.textSub),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (state.notes.isNotEmpty)
                        _SbNavItem(
                          icon: Icons.more_horiz_rounded,
                          gradient: const [Color(0xFF475569), Color(0xFF334155)],
                          label: 'Tất cả sổ ghi chú',
                          active: state.currentView == TngViewType.notes,
                          onTap: () {
                            Navigator.pop(context);
                            widget.onAllNotesTap();
                          },
                        ),

                      // Phần Lịch sử trò chuyện
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 16, 4),
                        child: Text(
                          'Lịch sử trò chuyện',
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
                                padding:
                                    const EdgeInsets.fromLTRB(18, 8, 18, 8),
                                child: Text(
                                  'Chưa có cuộc trò chuyện nào.',
                                  style:
                                      TextStyle(color: p.textSub, fontSize: 13),
                                ),
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                itemCount: state.sessions.length,
                                itemBuilder: (_, idx) {
                                  final s = state.sessions[idx];
                                  final isActive =
                                      state.currentView == TngViewType.chat &&
                                          s.id == state.currentSessionId;
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 2),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () {
                                        state.openSession(s.id);
                                        Navigator.pop(context);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.fromLTRB(
                                            12, 8.5, 6, 8.5),
                                        decoration: BoxDecoration(
                                          color: isActive
                                              ? p.userBubble
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: isActive
                                              ? Border.all(
                                                  color: p.userBubbleBorder)
                                              : null,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              s.pinned
                                                  ? Icons.push_pin_rounded
                                                  : Icons
                                                      .chat_bubble_outline_rounded,
                                              size: 16,
                                              color: isActive || s.pinned
                                                  ? p.accent
                                                  : p.textSub,
                                            ),
                                            const SizedBox(width: 11),
                                            Expanded(
                                              child: Text(
                                                s.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: isActive
                                                      ? p.accent
                                                      : p.textMain,
                                                  fontSize: 14,
                                                  fontWeight: isActive
                                                      ? FontWeight.w600
                                                      : FontWeight.w400,
                                                ),
                                              ),
                                            ),
                                            SpringTap(
                                              onTapWithOrigin: (pos) =>
                                                  _showSession3DotMenu(
                                                      context, s, pos),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(4),
                                                child: Icon(
                                                  Icons.more_vert_rounded,
                                                  size: 17,
                                                  color: p.textSub,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),

                      // Nút Cài đặt và trợ giúp (bánh răng xoay -> mở Menu nổi #set-menu V257)
                      Divider(height: 1, color: p.divider),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
                        child: SpringTap(
                          pressedScale: 0.96,
                          onTapWithOrigin: (pos) async {
                            setState(() => _gearRotated = !_gearRotated);
                            await showSettingsFloatingMenu(
                              context: context,
                              state: state,
                              origin: pos,
                            );
                            if (mounted) {
                              setState(() => _gearRotated = false);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                AnimatedRotation(
                                  turns: _gearRotated ? 0.5 : 0.0,
                                  duration: const Duration(milliseconds: 520),
                                  curve: Curves.easeOutBack,
                                  child: Icon(Icons.settings_rounded,
                                      size: 21, color: p.textSub),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Text(
                                    'Cài đặt và trợ giúp',
                                    style: TextStyle(
                                      color: p.textMain,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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
  final List<Color> gradient;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SbNavItem({
    required this.icon,
    required this.gradient,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: SpringTap(
        pressedScale: 0.96,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            color: active ? p.userBubble : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: active ? Border.all(color: p.userBubbleBorder) : null,
          ),
          child: Row(
            children: [
              TngIconBadge3D(
                icon: icon,
                gradient: gradient,
                size: 25,
                iconSize: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: active ? p.accent : p.textMain,
                    fontSize: 14.5,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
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
