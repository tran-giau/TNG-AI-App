import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:image_picker/image_picker.dart';
import '../models/tng_models.dart';
import '../services/ai_service.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';
import 'live_screen.dart';
import 'mailbox_and_notif_sheets.dart';
import 'settings_screens.dart';
import 'sidebar_drawer.dart';
import 'utilities_apps_screen.dart';

class HomeChatScreen extends StatefulWidget {
  final AppState state;
  const HomeChatScreen({super.key, required this.state});

  @override
  State<HomeChatScreen> createState() => _HomeChatScreenState();
}

class _HomeChatScreenState extends State<HomeChatScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  String? _stagedImagePath;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _inputCtrl.text.trim();
    final img = _stagedImagePath;
    if (text.isEmpty && img == null) return;
    _inputCtrl.clear();
    setState(() => _stagedImagePath = null);
    final fut = widget.state.sendChatPrompt(text, attachedImagePath: img);
    _scrollToBottom();
    await fut;
    _scrollToBottom();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1400,
        imageQuality: 86,
      );
      if (picked != null && mounted) {
        setState(() => _stagedImagePath = picked.path);
      }
    } catch (_) {}
  }

  void _openModelPicker(Offset origin) {
    const models = [
      ('Nhanh', 'Trả lời siêu tốc cho tác vụ hàng ngày'),
      ('Tư duy', 'Phân tích suy luận nhiều bước chặt chẽ'),
      ('Pro', 'Giải toán, lập trình nâng cao với TNG 1.0 Pro'),
      ('TNG AI Ultra', 'Chuyên sâu cao cấp nhất của TNG AI'),
    ];
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 24,
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                  child: Text(
                    'Chọn mô hình TNG AI 1.0',
                    style: TextStyle(
                      color: p.textMain,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                for (final (name, desc) in models)
                  SpringTap(
                    pressedScale: 0.96,
                    onTap: () {
                      widget.state.setModel(name);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: widget.state.selectedModel == name
                            ? p.userBubble
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name,
                                    style: TextStyle(
                                        color: p.textMain,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15)),
                                Text(desc,
                                    style: TextStyle(
                                        color: p.textSub, fontSize: 12.5)),
                              ],
                            ),
                          ),
                          if (widget.state.selectedModel == name)
                            Icon(Icons.check_circle_rounded,
                                color: p.accent, size: 20),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openToolsPicker(Offset origin) {
    const tools = [
      (Icons.image_outlined, 'Tạo hình ảnh'),
      (Icons.description_outlined, 'Tạo báo cáo'),
      (Icons.school_outlined, 'Học có hướng dẫn'),
      (Icons.slideshow_outlined, 'Tạo bài trình chiếu'),
      (Icons.code_rounded, 'Viết code'),
    ];
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 24,
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (ic, name) in tools)
                  SpringTap(
                    pressedScale: 0.96,
                    onTap: () {
                      widget.state.setActiveTool(
                        widget.state.activeTool == name ? null : name,
                      );
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        color: widget.state.activeTool == name
                            ? p.userBubble
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(ic, color: p.accent, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(name,
                                style: TextStyle(
                                    color: p.textMain,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14.5)),
                          ),
                          if (widget.state.activeTool == name)
                            Icon(Icons.check_rounded, color: p.accent, size: 18),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openSearchDialog() {
    final ctrl = TextEditingController();
    showIosMorphDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final p = TngPalette.of(ctx);
          final q = ctrl.text.trim().toLowerCase();
          final results = widget.state.sessions
              .where((s) =>
                  q.isEmpty ||
                  s.title.toLowerCase().contains(q) ||
                  s.messages.any((m) => m.text.toLowerCase().contains(q)))
              .toList();
          return LiquidGlassBox(
            borderRadius: 26,
            padding: const EdgeInsets.all(18),
            child: SizedBox(
              width: 350,
              height: 430,
              child: Column(
                children: [
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    onChanged: (_) => setLocal(() {}),
                    style: TextStyle(color: p.textMain),
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded, color: p.textSub),
                      hintText: 'Tìm cuộc trò chuyện...',
                      hintStyle: TextStyle(color: p.textSub),
                      filled: true,
                      fillColor: p.innerCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: results.isEmpty
                        ? Center(
                            child: Text('Không tìm thấy kết quả',
                                style: TextStyle(color: p.textSub)),
                          )
                        : ListView.builder(
                            itemCount: results.length,
                            itemBuilder: (_, i) {
                              final s = results[i];
                              return ListTile(
                                leading: Icon(Icons.history_rounded,
                                    color: p.accent),
                                title: Text(s.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: p.textMain)),
                                onTap: () {
                                  widget.state.openSession(s.id);
                                  Navigator.pop(ctx);
                                },
                              );
                            },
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
      animation: widget.state,
      builder: (context, _) {
        final p = TngPalette.of(context);
        final acc = widget.state.activeAccount;
        final session = widget.state.currentSession;
        final hasChat = session != null && session.messages.isNotEmpty;
        final initial = acc.name.isNotEmpty ? acc.name[0].toUpperCase() : 'K';

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: p.bgBottom,
          drawer: TngSidebarDrawer(
            state: widget.state,
            onSearchTap: _openSearchDialog,
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.35),
                radius: 1.25,
                colors: [p.bgTop, p.bgBottom],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Header nổi Liquid Glass
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                    child: Row(
                      children: [
                        SpringTap(
                          onTap: () => _scaffoldKey.currentState?.openDrawer(),
                          child: LiquidGlassBox(
                            borderRadius: 999,
                            blur: 14,
                            padding: const EdgeInsets.all(9),
                            child: Icon(Icons.menu_rounded,
                                color: p.textMain, size: 22),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SpringTap(
                          onTap: () {
                            if (hasChat) widget.state.startNewChat();
                          },
                          child: LiquidGlassBox(
                            borderRadius: 999,
                            blur: 14,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'TNG AI',
                                  style: TextStyle(
                                    color: p.textMain,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  widget.state.selectedModel,
                                  style: TextStyle(
                                    color: p.accent,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        SpringTap(
                          onTapWithOrigin: (pos) =>
                              showNotificationsModal(context, widget.state, pos),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              LiquidGlassBox(
                                borderRadius: 999,
                                blur: 14,
                                padding: const EdgeInsets.all(9),
                                child: Icon(Icons.notifications_none_rounded,
                                    color: p.textMain, size: 21),
                              ),
                              if (widget.state.unreadNotifCount > 0)
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF3B30),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${widget.state.unreadNotifCount}',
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
                        ),
                        const SizedBox(width: 10),
                        SpringTap(
                          onTapWithOrigin: (pos) =>
                              showAccountQuickModal(context, widget.state, pos),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(acc.colorValue),
                              border: Border.all(color: p.glassBorder, width: 1.5),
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
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Nội dung chính: Home hoặc Chat
                  Expanded(
                    child: hasChat
                        ? _buildChatList(p, session)
                        : _buildHomeView(p, acc.name),
                  ),

                  // Thanh nhập liệu nổi Liquid Glass
                  _buildComposer(p),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHomeView(TngPalette p, String userName) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GradientGlowText(
            'Xin chào $userName!',
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Hôm nay chúng ta sẽ làm gì?',
            style: TextStyle(
              color: p.textSub,
              fontSize: 28,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HomeChip(
                icon: Icons.auto_awesome_rounded,
                label: 'TNG Live Mới',
                gradientIcon: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => LiveScreen(state: widget.state)),
                ),
              ),
              _HomeChip(
                icon: Icons.code_rounded,
                label: 'Viết code',
                onTap: () {
                  widget.state.setActiveTool('Viết code');
                  _inputCtrl.text = 'Viết cho tôi đoạn code: ';
                },
              ),
              _HomeChip(
                icon: Icons.image_outlined,
                label: 'Tạo hình ảnh',
                onTap: () {
                  widget.state.setActiveTool('Tạo hình ảnh');
                  _inputCtrl.text = 'Vẽ một bức tranh: ';
                },
              ),
              _HomeChip(
                icon: Icons.school_outlined,
                label: 'Học có hướng dẫn',
                onTap: () {
                  widget.state.setActiveTool('Học có hướng dẫn');
                  _inputCtrl.text = 'Hãy hướng dẫn tôi học về: ';
                },
              ),
              _HomeChip(
                icon: Icons.wb_sunny_outlined,
                label: 'Thời tiết • Lịch',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const UtilitiesAppsScreen()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChatList(TngPalette p, ChatSession session) {
    final count = session.messages.length + (widget.state.isGenerating ? 1 : 0);
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      itemCount: count,
      itemBuilder: (_, idx) {
        if (idx >= session.messages.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                _aiAvatarBadge(),
                const SizedBox(width: 12),
                Text(
                  'TNG AI đang trả lời...',
                  style: TextStyle(color: p.textSub, fontSize: 14.5),
                ),
              ],
            ),
          );
        }
        final m = session.messages[idx];
        return m.isUser ? _buildUserMsg(p, m) : _buildAiMsg(p, m);
      },
    );
  }

  Widget _buildUserMsg(TngPalette p, ChatMessage m) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: p.userBubble,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: p.userBubbleBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (m.localImagePath != null && File(m.localImagePath!).existsSync())
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    File(m.localImagePath!),
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            Text(
              m.text,
              style: TextStyle(
                color: p.textMain,
                fontSize: 15.5,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiMsg(TngPalette p, ChatMessage m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _aiAvatarBadge(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (m.imageUrl != null && m.imageUrl!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.network(
                        m.imageUrl!,
                        fit: BoxFit.cover,
                        loadingBuilder: (_, child, progress) => progress == null
                            ? child
                            : Container(
                                height: 220,
                                alignment: Alignment.center,
                                color: p.innerCard,
                                child: const CircularProgressIndicator(),
                              ),
                      ),
                    ),
                  ),
                MarkdownBody(
                  data: m.text,
                  selectable: true,
                  styleSheet: MarkdownStyleSheet(
                    p: TextStyle(color: p.textMain, fontSize: 15.5, height: 1.6),
                    h1: TextStyle(
                        color: p.textMain,
                        fontSize: 21,
                        fontWeight: FontWeight.w700),
                    h2: TextStyle(
                        color: p.textMain,
                        fontSize: 18.5,
                        fontWeight: FontWeight.w700),
                    h3: TextStyle(
                        color: p.textMain,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700),
                    code: TextStyle(
                      color: const Color(0xFFFF7B72),
                      backgroundColor: p.innerCard,
                      fontFamily: 'monospace',
                      fontSize: 13.5,
                    ),
                    codeblockDecoration: BoxDecoration(
                      color: p.isLight
                          ? const Color(0xFFEFF3F8)
                          : const Color(0xAA0C0E16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.glassBorder),
                    ),
                    listBullet: TextStyle(color: p.accent, fontSize: 15),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _msgActionBtn(
                      p,
                      Icons.copy_rounded,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: m.text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã sao chép câu trả lời'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    _msgActionBtn(
                      p,
                      Icons.volume_up_outlined,
                      onTap: () => AiService.speak(m.text),
                    ),
                    _msgActionBtn(
                      p,
                      m.liked
                          ? Icons.thumb_up_rounded
                          : Icons.thumb_up_outlined,
                      active: m.liked,
                      onTap: () =>
                          widget.state.toggleReaction(m.id, like: true),
                    ),
                    _msgActionBtn(
                      p,
                      Icons.refresh_rounded,
                      onTap: widget.state.regenerateLastReply,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiAvatarBadge() {
    return Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: TngPalette.aiGradient),
      ),
      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 16),
    );
  }

  Widget _msgActionBtn(
    TngPalette p,
    IconData icon, {
    bool active = false,
    required VoidCallback onTap,
  }) {
    return SpringTap(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 12, top: 4, bottom: 4),
        child: Icon(
          icon,
          size: 18,
          color: active ? p.accent : p.textSub,
        ),
      ),
    );
  }

  Widget _buildComposer(TngPalette p) {
    final hasText = _inputCtrl.text.trim().isNotEmpty || _stagedImagePath != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: LiquidGlassBox(
        borderRadius: 28,
        blur: 18,
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_stagedImagePath != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(_stagedImagePath!),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      right: -6,
                      top: -6,
                      child: GestureDetector(
                        onTap: () => setState(() => _stagedImagePath = null),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.danger,
                          ),
                          child: const Icon(Icons.close,
                              color: Colors.white, size: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (widget.state.activeTool != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.userBubble,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.userBubbleBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.state.activeTool!,
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => widget.state.setActiveTool(null),
                        child: Icon(Icons.close_rounded,
                            size: 14, color: p.accent),
                      ),
                    ],
                  ),
                ),
              ),
            TextField(
              controller: _inputCtrl,
              minLines: 1,
              maxLines: 4,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _send(),
              style: TextStyle(color: p.textMain, fontSize: 15.5),
              decoration: InputDecoration(
                hintText: 'Hỏi TNG AI bất cứ điều gì...',
                hintStyle: TextStyle(color: p.textSub),
                isDense: true,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 6),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                SpringTap(
                  onTap: _pickImage,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(Icons.add_photo_alternate_outlined,
                        color: p.textSub, size: 22),
                  ),
                ),
                const SizedBox(width: 4),
                SpringTap(
                  onTapWithOrigin: _openToolsPicker,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.innerCard,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.tune_rounded, color: p.textSub, size: 16),
                        const SizedBox(width: 5),
                        Text('Công cụ',
                            style: TextStyle(
                                color: p.textSub,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                SpringTap(
                  onTapWithOrigin: _openModelPicker,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.innerCard,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Text(
                          widget.state.selectedModel,
                          style: TextStyle(
                            color: p.textMain,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            color: p.textSub, size: 17),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SpringTap(
                  onTap: hasText
                      ? _send
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LiveScreen(state: widget.state),
                            ),
                          ),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: hasText
                            ? [p.accent, const Color(0xFF4285F4)]
                            : TngPalette.aiGradient,
                      ),
                    ),
                    child: Icon(
                      hasText
                          ? Icons.arrow_upward_rounded
                          : Icons.graphic_eq_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool gradientIcon;
  final VoidCallback onTap;

  const _HomeChip({
    required this.icon,
    required this.label,
    this.gradientIcon = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return SpringTap(
      onTap: onTap,
      child: LiquidGlassBox(
        borderRadius: 999,
        blur: 12,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 19,
              color: gradientIcon ? const Color(0xFF9B72CB) : p.accent,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: p.textMain,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
