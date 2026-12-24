import 'dart:io';
import 'package:flutter/material.dart';
import '../models/tng_models.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';

class NotesScreen extends StatelessWidget {
  final AppState state;
  const NotesScreen({super.key, required this.state});

  void _openEditor(BuildContext context, {NoteItem? note}) {
    final titleCtrl = TextEditingController(text: note?.title ?? '');
    final bodyCtrl = TextEditingController(text: note?.content ?? '');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) {
          final p = TngPalette.of(ctx);
          return Scaffold(
            backgroundColor: p.bgBottom,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.accent),
                onPressed: () => Navigator.pop(ctx),
              ),
              title: Text(
                note == null ? 'Ghi chú mới' : 'Chỉnh sửa ghi chú',
                style: TextStyle(color: p.textMain, fontSize: 17),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await state.saveNote(
                      id: note?.id,
                      title: titleCtrl.text,
                      content: bodyCtrl.text,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(
                    'Lưu',
                    style: TextStyle(
                      color: p.accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  TextField(
                    controller: titleCtrl,
                    style: TextStyle(
                      color: p.textMain,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Tiêu đề sổ ghi chú...',
                      hintStyle: TextStyle(color: p.textSub),
                      border: InputBorder.none,
                    ),
                  ),
                  Divider(color: p.divider),
                  Expanded(
                    child: TextField(
                      controller: bodyCtrl,
                      maxLines: null,
                      expands: true,
                      style: TextStyle(
                        color: p.textMain,
                        fontSize: 15.5,
                        height: 1.6,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Bắt đầu viết nội dung tại đây...',
                        hintStyle: TextStyle(color: p.textSub),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        final list = state.notes;
        return Scaffold(
          backgroundColor: p.bgBottom,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.accent),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Sổ ghi chú',
              style: TextStyle(color: p.textMain, fontWeight: FontWeight.w600),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.add_circle_outline_rounded, color: p.accent),
                onPressed: () => _openEditor(context),
              ),
            ],
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [p.bgTop, p.bgBottom],
              ),
            ),
            child: list.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.menu_book_rounded, size: 64, color: p.textSub),
                        const SizedBox(height: 12),
                        Text(
                          'Chưa có sổ ghi chú nào',
                          style: TextStyle(
                            color: p.textMain,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SpringTap(
                          onTap: () => _openEditor(context),
                          child: LiquidGlassBox(
                            borderRadius: 999,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            child: Text(
                              '+ Tạo ghi chú đầu tiên',
                              style: TextStyle(
                                color: p.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.95,
                    ),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final n = list[i];
                      return SpringTap(
                        onTap: () => _openEditor(context, note: n),
                        child: LiquidGlassBox(
                          borderRadius: 22,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (n.pinned)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 4),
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
                                  GestureDetector(
                                    onTap: () => state.deleteNote(n.id),
                                    child: Icon(Icons.close_rounded,
                                        size: 18, color: p.textSub),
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
                                    height: 1.45,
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
    final p = TngPalette.of(context);
    final imgs = state.galleryImages;

    return Scaffold(
      backgroundColor: p.bgBottom,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.accent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Nội dung của tôi',
          style: TextStyle(color: p.textMain, fontWeight: FontWeight.w600),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.2,
            colors: [p.bgTop, p.bgBottom],
          ),
        ),
        child: imgs.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.photo_library_outlined,
                        size: 64, color: p.textSub),
                    const SizedBox(height: 12),
                    Text(
                      'Chưa có ảnh AI hoặc tệp nào',
                      style: TextStyle(
                        color: p.textMain,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Hãy thử dùng công cụ Tạo hình ảnh trong đoạn chat.',
                      style: TextStyle(color: p.textSub, fontSize: 13.5),
                    ),
                  ],
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(14),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: imgs.length,
                itemBuilder: (_, i) {
                  final src = imgs[i];
                  final isFile = src.startsWith('file://');
                  final widgetImg = isFile
                      ? Image.file(File(src.substring(7)), fit: BoxFit.cover)
                      : Image.network(src, fit: BoxFit.cover);
                  return SpringTap(
                    onTapWithOrigin: (pos) {
                      showIosMorphDialog(
                        context: context,
                        origin: pos,
                        builder: (ctx) => ClipRRect(
                          borderRadius: BorderRadius.circular(26),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 360,
                              maxHeight: 500,
                            ),
                            child: InteractiveViewer(child: widgetImg),
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: widgetImg,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
