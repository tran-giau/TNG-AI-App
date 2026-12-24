import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/tng_models.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';

/// Mở trình soạn thảo Sổ ghi chú chuẩn V257 (có thanh công cụ định dạng, Lưu, Thoát)
void openTngNoteEditor(BuildContext context, AppState state, {NoteItem? note}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => _TngNoteEditorScreen(state: state, note: note),
    ),
  );
}

class _TngNoteEditorScreen extends StatefulWidget {
  final AppState state;
  final NoteItem? note;
  const _TngNoteEditorScreen({required this.state, this.note});

  @override
  State<_TngNoteEditorScreen> createState() => _TngNoteEditorScreenState();
}

class _TngNoteEditorScreenState extends State<_TngNoteEditorScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  String _styleLabel = 'Văn bản';
  TextAlign _align = TextAlign.left;
  bool _bold = false;
  bool _italic = false;
  bool _underline = false;
  Color? _textColor;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _bodyCtrl = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _insertPrefix(String prefix) {
    final text = _bodyCtrl.text;
    final sel = _bodyCtrl.selection;
    final idx = sel.isValid ? sel.start : text.length;
    final before = text.substring(0, idx);
    final after = text.substring(idx);
    final sep = before.isNotEmpty && !before.endsWith('\n') ? '\n' : '';
    final inserted = '$sep$prefix';
    _bodyCtrl.value = TextEditingValue(
      text: '$before$inserted$after',
      selection: TextSelection.collapsed(offset: before.length + inserted.length),
    );
  }

  void _openStyleDropdown(Offset origin) {
    showAnchoredGlassMenu(
      context: context,
      origin: origin,
      width: 170,
      actions: [
        TngMenuAction(
          icon: Icons.notes_rounded,
          label: 'Văn bản',
          onTap: () => setState(() => _styleLabel = 'Văn bản'),
        ),
        TngMenuAction(
          icon: Icons.title_rounded,
          label: 'Tiêu đề lớn',
          onTap: () => setState(() => _styleLabel = 'Tiêu đề lớn'),
        ),
        TngMenuAction(
          icon: Icons.text_fields_rounded,
          label: 'Tiêu đề vừa',
          onTap: () => setState(() => _styleLabel = 'Tiêu đề vừa'),
        ),
        TngMenuAction(
          icon: Icons.format_size_rounded,
          label: 'Tiêu đề nhỏ',
          onTap: () => setState(() => _styleLabel = 'Tiêu đề nhỏ'),
        ),
      ],
    );
  }

  double get _editorFontSize => switch (_styleLabel) {
        'Tiêu đề lớn' => 24,
        'Tiêu đề vừa' => 20,
        'Tiêu đề nhỏ' => 17.5,
        _ => 16,
      };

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
              // Header của trình soạn thảo (#notebook-overlay)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
                decoration: BoxDecoration(
                  color: p.isLight
                      ? const Color(0xCCFFFFFF)
                      : const Color(0x99141724),
                  border: Border(bottom: BorderSide(color: p.divider)),
                ),
                child: Row(
                  children: [
                    SpringTap(
                      onTap: () => Navigator.pop(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back_ios_new_rounded,
                                size: 16, color: p.accent),
                            const SizedBox(width: 4),
                            Text(
                              'Thoát',
                              style: TextStyle(
                                color: p.accent,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _titleCtrl.text.trim().isEmpty
                            ? (widget.note == null ? 'Sổ ghi chú mới' : widget.note!.title)
                            : _titleCtrl.text.trim(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textMain,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SpringTap(
                      onTap: () async {
                        await widget.state.saveNote(
                          id: widget.note?.id,
                          title: _titleCtrl.text,
                          content: _bodyCtrl.text,
                        );
                        if (context.mounted) {
                          showTngToast(context, 'Đã lưu sổ ghi chú');
                          Navigator.pop(context);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: p.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Lưu',
                          style: TextStyle(
                            color: p.isLight ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Thanh công cụ định dạng trượt ngang (#note-toolbar-scroll)
              Container(
                height: 52,
                decoration: BoxDecoration(
                  color: p.innerCard,
                  border: Border(bottom: BorderSide(color: p.divider)),
                ),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  children: [
                    SpringTap(
                      onTapWithOrigin: _openStyleDropdown,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: p.glassFill,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.glassBorder),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _styleLabel,
                              style: TextStyle(
                                color: p.textMain,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.keyboard_arrow_down_rounded,
                                size: 16, color: p.textSub),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _toolGroup(p, [
                      _toolIcon(p, Icons.format_bold_rounded, _bold,
                          () => setState(() => _bold = !_bold)),
                      _toolIcon(p, Icons.format_italic_rounded, _italic,
                          () => setState(() => _italic = !_italic)),
                      _toolIcon(p, Icons.format_underlined_rounded, _underline,
                          () => setState(() => _underline = !_underline)),
                    ]),
                    const SizedBox(width: 8),
                    _toolGroup(p, [
                      _toolIcon(p, Icons.format_list_bulleted_rounded, false,
                          () => _insertPrefix('• ')),
                      _toolIcon(p, Icons.format_list_numbered_rounded, false,
                          () => _insertPrefix('1. ')),
                      _toolIcon(p, Icons.check_box_outlined, false,
                          () => _insertPrefix('☐ ')),
                    ]),
                    const SizedBox(width: 8),
                    _toolGroup(p, [
                      _toolIcon(p, Icons.format_align_left_rounded,
                          _align == TextAlign.left,
                          () => setState(() => _align = TextAlign.left)),
                      _toolIcon(p, Icons.format_align_center_rounded,
                          _align == TextAlign.center,
                          () => setState(() => _align = TextAlign.center)),
                      _toolIcon(p, Icons.format_align_right_rounded,
                          _align == TextAlign.right,
                          () => setState(() => _align = TextAlign.right)),
                    ]),
                    const SizedBox(width: 8),
                    _toolGroup(p, [
                      SpringTap(
                        onTap: () {
                          final colors = <Color?>[
                            null,
                            const Color(0xFF60A5FA),
                            const Color(0xFF34D399),
                            const Color(0xFFFBBF24),
                            const Color(0xFFF87171),
                          ];
                          final nextIdx = (colors.indexOf(_textColor) + 1) % colors.length;
                          setState(() => _textColor = colors[nextIdx]);
                        },
                        child: Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SweepGradient(
                              colors: [
                                Color(0xFFFF3B30),
                                Color(0xFFFFCC00),
                                Color(0xFF34C759),
                                Color(0xFF007AFF),
                                Color(0xFFAF52DE),
                                Color(0xFFFF3B30),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _toolIcon(p, Icons.format_clear_rounded, false, () {
                        setState(() {
                          _styleLabel = 'Văn bản';
                          _align = TextAlign.left;
                          _bold = false;
                          _italic = false;
                          _underline = false;
                          _textColor = null;
                        });
                      }),
                    ]),
                  ],
                ),
              ),

              // Vùng nhập liệu chính
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _titleCtrl,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(
                          color: p.textMain,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Tiêu đề...',
                          hintStyle: TextStyle(color: p.textSub),
                          border: InputBorder.none,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: TextField(
                          controller: _bodyCtrl,
                          maxLines: null,
                          expands: true,
                          textAlign: _align,
                          textAlignVertical: TextAlignVertical.top,
                          style: TextStyle(
                            color: _textColor ?? p.textMain,
                            fontSize: _editorFontSize,
                            height: 1.7,
                            fontWeight:
                                _bold ? FontWeight.w700 : FontWeight.w400,
                            fontStyle:
                                _italic ? FontStyle.italic : FontStyle.normal,
                            decoration: _underline
                                ? TextDecoration.underline
                                : TextDecoration.none,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Bắt đầu viết...',
                            hintStyle: TextStyle(color: p.textSub),
                            border: InputBorder.none,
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
      ),
    );
  }

  Widget _toolGroup(TngPalette p, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: p.glassFill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.glassBorder),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  Widget _toolIcon(
      TngPalette p, IconData icon, bool active, VoidCallback onTap) {
    return SpringTap(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: active ? p.userBubble : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 17, color: active ? p.accent : p.textMain),
      ),
    );
  }
}

/// Nội dung trang Tất cả sổ ghi chú (#all-notes-view) dùng nhúng trong HomeChatScreen hoặc mở riêng
class NotesViewContent extends StatelessWidget {
  final AppState state;
  const NotesViewContent({super.key, required this.state});

  void _openNote3DotMenu(BuildContext context, NoteItem note, Offset origin) {
    showAnchoredGlassMenu(
      context: context,
      origin: origin,
      width: 230,
      actions: [
        TngMenuAction(
          icon: note.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
          label: note.pinned ? 'Bỏ ghim' : 'Ghim',
          onTap: () => state.togglePinNote(note.id),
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
                    width: 320,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Đổi tên sổ ghi chú',
                            style: TextStyle(
                                color: p2.textMain,
                                fontSize: 17,
                                fontWeight: FontWeight.w600)),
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
                                  state.renameNote(note.id, c.text);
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
            state.deleteNote(note.id);
            showTngToast(context, 'Đã xóa sổ ghi chú');
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tất cả sổ ghi chú',
                style: TextStyle(
                  color: p.textMain,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            SpringTap(
              onTap: () => openTngNoteEditor(context, state),
              child: LiquidPillBox(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 18, color: p.accent),
                    const SizedBox(width: 4),
                    Text(
                      'Mới',
                      style: TextStyle(
                        color: p.accent,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (state.notes.isEmpty)
          LiquidGlassBox(
            borderRadius: 22,
            padding: const EdgeInsets.all(26),
            child: Column(
              children: [
                const TngIconBadge3D(
                  icon: Icons.note_alt_rounded,
                  gradient: [Color(0xFFFACC15), Color(0xFFF59E0B)],
                  size: 52,
                  iconSize: 28,
                ),
                const SizedBox(height: 14),
                Text(
                  'Chưa có sổ ghi chú nào',
                  style: TextStyle(
                    color: p.textMain,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tạo sổ ghi chú để lưu nhanh ý tưởng, công thức hoặc bài học ngay trong TNG AI.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textSub, fontSize: 13.5),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.96,
            ),
            itemCount: state.notes.length,
            itemBuilder: (ctx, idx) {
              final n = state.notes[idx];
              return SpringTap(
                onTap: () => openTngNoteEditor(context, state, note: n),
                child: LiquidGlassBox(
                  borderRadius: 20,
                  blur: 14,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (n.pinned)
                            Padding(
                              padding: const EdgeInsets.only(right: 5),
                              child: Icon(Icons.push_pin_rounded,
                                  size: 14, color: p.accent),
                            ),
                          Expanded(
                            child: Text(
                              n.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textMain,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          SpringTap(
                            onTapWithOrigin: (pos) =>
                                _openNote3DotMenu(context, n, pos),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(Icons.more_vert_rounded,
                                  size: 18, color: p.textSub),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          n.content.isEmpty
                              ? '(Chưa có nội dung)'
                              : n.content,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textSub,
                            fontSize: 13,
                            height: 1.42,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Nội dung trang Thư viện / Nội dung của tôi (#my-content-view)
class LibraryViewContent extends StatelessWidget {
  final AppState state;
  const LibraryViewContent({super.key, required this.state});

  void _openImageViewer(BuildContext context, String item, Offset origin) {
    final isFile = item.startsWith('file://');
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 28,
          translucentPopover: true,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: isFile
                      ? Image.file(
                          File(item.replaceFirst('file://', '')),
                          fit: BoxFit.contain,
                        )
                      : Image.network(item, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SpringTap(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: item));
                      showTngToast(ctx, 'Đã sao chép đường dẫn hình ảnh');
                    },
                    child: LiquidPillBox(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Icon(Icons.copy_rounded, size: 15, color: p.accent),
                          const SizedBox(width: 6),
                          Text('Sao chép',
                              style: TextStyle(
                                  color: p.textMain,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SpringTap(
                    onTap: () => Navigator.pop(ctx),
                    child: LiquidPillBox(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text('Đóng',
                          style: TextStyle(
                              color: p.textSub,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    final imgs = state.galleryImages;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
      children: [
        Text(
          'Nội dung của tôi',
          style: TextStyle(
            color: p.textMain,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 16),
        if (imgs.isEmpty)
          LiquidGlassBox(
            borderRadius: 22,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const TngIconBadge3D(
                  icon: Icons.photo_library_rounded,
                  gradient: [Color(0xFFA855F7), Color(0xFF3B82F6)],
                  size: 46,
                  iconSize: 24,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thư viện ảnh & tệp đang trống',
                        style: TextStyle(
                          color: p.textMain,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hình ảnh bạn đính kèm hoặc tạo bằng TNG AI sẽ tự động lưu gọn tại đây.',
                        style: TextStyle(color: p.textSub, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else ...[
          Text(
            'Hình ảnh & Tệp đã tạo (${imgs.length})',
            style: TextStyle(
              color: p.textSub,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: imgs.length,
            itemBuilder: (_, idx) {
              final item = imgs[idx];
              final isFile = item.startsWith('file://');
              return SpringTap(
                onTapWithOrigin: (pos) => _openImageViewer(context, item, pos),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: p.glassFill,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.glassBorder),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: isFile
                        ? Image.file(
                            File(item.replaceFirst('file://', '')),
                            fit: BoxFit.cover,
                          )
                        : Image.network(item, fit: BoxFit.cover),
                  ),
                ),
              );
            },
          ),
        ],
        if (state.notes.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            'Sổ ghi chú gần đây (${state.notes.length})',
            style: TextStyle(
              color: p.textSub,
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          for (final n in state.notes.take(4))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SpringTap(
                onTap: () => openTngNoteEditor(context, state, note: n),
                child: LiquidGlassBox(
                  borderRadius: 18,
                  blur: 12,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                  child: Row(
                    children: [
                      const TngIconBadge3D(
                        icon: Icons.description_rounded,
                        gradient: [Color(0xFFFACC15), Color(0xFFF59E0B)],
                        size: 32,
                        iconSize: 17,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textMain,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (n.content.isNotEmpty)
                              Text(
                                n.content,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    TextStyle(color: p.textSub, fontSize: 12.5),
                              ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: p.textSub),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Standalone screen wrappers (giữ tương thích khi điều hướng bằng Navigator)
class NotesScreen extends StatelessWidget {
  final AppState state;
  const NotesScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Scaffold(
          backgroundColor: p.bgBottom,
          body: TngAmbientStage(
            view: TngViewType.notes,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 14, 4),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_ios_new_rounded,
                              color: p.accent),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                  Expanded(child: NotesViewContent(state: state)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class MyLibraryScreen extends StatelessWidget {
  final AppState state;
  const MyLibraryScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        return Scaffold(
          backgroundColor: p.bgBottom,
          body: TngAmbientStage(
            view: TngViewType.library,
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 14, 4),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back_ios_new_rounded,
                              color: p.accent),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                  Expanded(child: LibraryViewContent(state: state)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
