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
import 'notes_and_library_screen.dart';
import 'settings_screens.dart';
import 'sidebar_drawer.dart';

class HomeChatScreen extends StatefulWidget {
  final AppState state;
  const HomeChatScreen({super.key, required this.state});

  @override
  State<HomeChatScreen> createState() => _HomeChatScreenState();
}

class _HomeChatScreenState extends State<HomeChatScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _inputCtrl = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final ScrollController _scrollCtrl = ScrollController();

  late final AnimationController _borderFlowCtrl;
  String? _stagedImagePath;
  bool _inputFocused = false;
  bool _modelMenuOpen = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _borderFlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _inputFocus.addListener(() {
      if (!mounted) return;
      final focused = _inputFocus.hasFocus;
      setState(() => _inputFocused = focused);
      if (focused) {
        _borderFlowCtrl.repeat(reverse: true);
      } else {
        _borderFlowCtrl.stop();
      }
    });
  }

  @override
  void dispose() {
    _borderFlowCtrl.dispose();
    _inputCtrl.dispose();
    _searchCtrl.dispose();
    _inputFocus.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 140,
          duration: const Duration(milliseconds: 340),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _fillInput(String prefix) {
    _inputCtrl.text = prefix;
    _inputCtrl.selection = TextSelection.collapsed(offset: prefix.length);
    setState(() {});
    _inputFocus.requestFocus();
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

  /// Menu nổi nút + (#m-att-h / #m-att-c) chuẩn 5 mục V257
  void _openAttachMenu(Offset origin) {
    showAnchoredGlassMenu(
      context: context,
      origin: origin,
      width: 242,
      actions: [
        TngMenuAction(
          icon: Icons.upload_file_rounded,
          badgeGradient: const [Color(0xFF38BDF8), Color(0xFF2563EB)],
          label: 'Tải tệp lên',
          onTap: _pickImage,
        ),
        TngMenuAction(
          icon: Icons.add_to_drive_rounded,
          badgeGradient: const [Color(0xFF34D399), Color(0xFF059669)],
          label: 'Thêm từ Drive',
          onTap: _pickImage,
        ),
        TngMenuAction(
          icon: Icons.photo_outlined,
          badgeGradient: const [Color(0xFFA855F7), Color(0xFF6366F1)],
          label: 'Ảnh',
          onTap: _pickImage,
        ),
        TngMenuAction(
          icon: Icons.code_rounded,
          badgeGradient: const [Color(0xFF60A5FA), Color(0xFF4F46E5)],
          label: 'Nhập mã',
          onTap: () => _fillInput('Hãy kiểm tra và tối ưu đoạn mã này:\n```\n\n```'),
        ),
        TngMenuAction(
          icon: Icons.menu_book_rounded,
          badgeGradient: const [Color(0xFFFACC15), Color(0xFFF59E0B)],
          label: 'NotebookLM',
          onTap: () => openNotebookLmScreen(context, widget.state),
        ),
      ],
    );
  }

  /// Menu nổi Công cụ (#m-tool-h / #m-tool-c) chuẩn 6 công cụ + Labs Trí thông minh cá nhân
  void _openToolsPicker(Offset origin) {
    showAnchoredGlassMenu(
      context: context,
      origin: origin,
      width: 286,
      actions: [
        TngMenuAction(
          icon: Icons.image_outlined,
          badgeGradient: const [Color(0xFFEC4899), Color(0xFFF97316)],
          label: 'Tạo hình ảnh',
          onTap: () => widget.state.setActiveTool('Tạo hình ảnh'),
        ),
        TngMenuAction(
          icon: Icons.draw_rounded,
          badgeGradient: const [Color(0xFF38BDF8), Color(0xFF6366F1)],
          label: 'Canvas',
          onTap: () => widget.state.setActiveTool('Canvas'),
        ),
        TngMenuAction(
          icon: Icons.auto_awesome_rounded,
          badgeGradient: const [Color(0xFF60A5FA), Color(0xFF9B72CB)],
          label: 'Deep Research',
          onTap: () => widget.state.setActiveTool('Deep Research'),
        ),
        TngMenuAction(
          icon: Icons.videocam_rounded,
          badgeGradient: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
          label: 'Tạo video',
          onTap: () => widget.state.setActiveTool('Tạo video'),
        ),
        TngMenuAction(
          icon: Icons.music_note_rounded,
          badgeGradient: const [Color(0xFFF43F5E), Color(0xFFFB923C)],
          label: 'Tạo nhạc',
          badge: 'Mới',
          onTap: () => widget.state.setActiveTool('Tạo nhạc'),
        ),
        TngMenuAction(
          icon: Icons.school_rounded,
          badgeGradient: const [Color(0xFFF97316), Color(0xFFEA580C)],
          label: 'Học có hướng dẫn',
          onTap: () => widget.state.setActiveTool('Học có hướng dẫn'),
        ),
      ],
      footer: StatefulBuilder(
        builder: (fCtx, setF) {
          final p = TngPalette.of(fCtx);
          return Padding(
            padding: const EdgeInsets.fromLTRB(15, 10, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Các tính năng thử nghiệm',
                      style: TextStyle(
                        color: p.textSub,
                        fontSize: 12.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.userBubble,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '🔬 Labs',
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trí thông minh cá nhân',
                            style: TextStyle(
                              color: p.textMain,
                              fontSize: 13.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Cá nhân hoá cuộc trò chuyện khi cần thiết',
                            style: TextStyle(color: p.textSub, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: widget.state.personalIntelligenceEnabled,
                      activeColor: p.accent,
                      onChanged: (v) async {
                        await widget.state.setPersonalIntelligence(v);
                        setF(() {});
                      },
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Menu nổi chọn chế độ Model (#m-mod-h / #m-mod-c) chuẩn V257
  void _openModelPicker(Offset origin) async {
    const models = [
      ('Nhanh', 'Trả lời nhanh', false),
      ('Tư duy', 'Giải quyết các vấn đề phức tạp', false),
      ('Pro', 'Giải toán nâng cao với 1.0 Pro', false),
      ('TNG AI Ultra', 'Cao nhất', true),
    ];
    setState(() => _modelMenuOpen = true);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Chọn mô hình',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (ctx, _, __) {
        final media = MediaQuery.of(ctx);
        const w = 304.0;
        final left = (origin.dx - w + 40)
            .clamp(12.0, (media.size.width - w - 12.0).clamp(12.0, media.size.width));
        final bottom = (media.size.height - origin.dy + 12)
            .clamp(media.padding.bottom + 84.0, media.size.height - 220.0);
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
              bottom: bottom,
              width: w,
              child: Material(
                color: Colors.transparent,
                child: LiquidGlassBox(
                  borderRadius: 24,
                  blur: 22,
                  translucentPopover: true,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 6, 18, 10),
                        child: Text(
                          'TNG AI 1.0',
                          style: TextStyle(
                            color: p.textMain,
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                          ),
                        ),
                      ),
                      Divider(height: 1, color: p.divider),
                      for (final (name, desc, isUpgrade) in models)
                        SpringTap(
                          pressedScale: 0.97,
                          onTap: () {
                            Navigator.of(ctx).pop();
                            if (isUpgrade && widget.state.userTier != 'Ultra') {
                              openSubscriptionScreen(context, widget.state);
                            } else {
                              widget.state.setModel(name);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 11),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: TextStyle(
                                          color: p.textMain,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14.8,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        desc,
                                        style: TextStyle(
                                            color: p.textSub, fontSize: 12.5),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isUpgrade &&
                                    widget.state.userTier != 'Ultra')
                                  Text(
                                    'Nâng cấp',
                                    style: TextStyle(
                                      color: p.accent,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  )
                                else if (widget.state.selectedModel == name)
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: p.accent,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color:
                                          p.isLight ? Colors.white : Colors.black,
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
        return Opacity(
          opacity: fade.clamp(0.0, 1.0),
          child: Transform.scale(
            alignment: const Alignment(0.85, 0.9),
            scale: (0.04 + 0.96 * curved.value).clamp(0.04, 1.05),
            child: child,
          ),
        );
      },
    );
    if (mounted) setState(() => _modelMenuOpen = false);
  }

  /// Menu 3 chấm dưới tin nhắn AI (.ai-options-menu) trong suốt chuẩn PC
  void _openAi3DotMenu(ChatMessage m, Offset origin) {
    showAnchoredGlassMenu(
      context: context,
      origin: origin,
      width: 218,
      actions: [
        TngMenuAction(
          icon: Icons.volume_up_rounded,
          label: 'Đọc to văn bản',
          onTap: () {
            AiService.speak(m.text);
            showTngToast(context, 'Đang đọc câu trả lời...');
          },
        ),
        TngMenuAction(
          icon: Icons.share_outlined,
          label: 'Chia sẻ',
          onTap: () {
            Clipboard.setData(ClipboardData(text: m.text));
            showTngToast(context, 'Đã sao chép nội dung để chia sẻ');
          },
        ),
        TngMenuAction(
          icon: Icons.flag_outlined,
          iconColor: const Color(0xFFF59E0B),
          label: 'Báo cáo vấn đề',
          onTap: () => _openReportDialog(origin),
        ),
        TngMenuAction(
          icon: Icons.delete_outline_rounded,
          label: 'Xóa tin nhắn',
          isDanger: true,
          onTap: () {
            widget.state.deleteMessage(m.id);
            showTngToast(context, 'Đã xóa tin nhắn');
          },
        ),
      ],
    );
  }

  void _openReportDialog(Offset origin) {
    const reasons = [
      'Thông tin chưa chính xác',
      'Nội dung không phù hợp',
      'Câu trả lời bị lặp hoặc lỗi định dạng',
      'Lý do khác',
    ];
    String selected = reasons.first;
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final p = TngPalette.of(ctx);
          return LiquidGlassBox(
            borderRadius: 28,
            translucentPopover: true,
            padding: const EdgeInsets.all(22),
            child: SizedBox(
              width: 346,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Báo cáo vấn đề',
                    style: TextStyle(
                      color: p.textMain,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Chọn lý do bạn muốn báo cáo câu trả lời này:',
                    style: TextStyle(color: p.textSub, fontSize: 13.5),
                  ),
                  const SizedBox(height: 14),
                  for (final r in reasons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SpringTap(
                        pressedScale: 0.97,
                        onTap: () => setS(() => selected = r),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected == r ? p.userBubble : p.innerCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected == r
                                  ? p.userBubbleBorder
                                  : p.glassBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected == r
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 18,
                                color: selected == r ? p.accent : p.textSub,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  r,
                                  style: TextStyle(
                                    color: p.textMain,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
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
                          onPressed: () {
                            widget.state.logActivity('Báo cáo phản hồi AI', selected);
                            Navigator.pop(ctx);
                            showTngToast(context, 'Đã gửi báo cáo. Cảm ơn bạn!');
                          },
                          child: const Text('Gửi báo cáo'),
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

  void _openVoiceSheet(Offset origin) {
    final c = TextEditingController();
    showIosMorphDialog(
      context: context,
      origin: origin,
      builder: (ctx) {
        final p = TngPalette.of(ctx);
        return LiquidGlassBox(
          borderRadius: 28,
          translucentPopover: true,
          padding: const EdgeInsets.all(22),
          child: SizedBox(
            width: 330,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BreathingGlowCircle(
                  size: 58,
                  gradient: TngPalette.aiGradient,
                  glowColor: const Color(0xFF9B72CB),
                  child: const Icon(Icons.mic_rounded,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(height: 14),
                Text(
                  'Nhập nhanh bằng giọng nói / Live',
                  style: TextStyle(
                    color: p.textMain,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: c,
                  autofocus: true,
                  style: TextStyle(color: p.textMain),
                  decoration: InputDecoration(
                    hintText: 'Nói hoặc nhập câu hỏi nhanh...',
                    hintStyle: TextStyle(color: p.textSub),
                    filled: true,
                    fillColor: p.innerCard,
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
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => LiveScreen(state: widget.state)),
                          );
                        },
                        child: Text('Mở TNG Live',
                            style: TextStyle(color: p.accent)),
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
                        onPressed: () {
                          final q = c.text.trim();
                          Navigator.pop(ctx);
                          if (q.isNotEmpty) {
                            _inputCtrl.text = q;
                            _send();
                          }
                        },
                        child: const Text('Gửi'),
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
      builder: (context, _) {
        final p = TngPalette.of(context);
        final acc = widget.state.activeAccount;
        final session = widget.state.currentSession;
        final view = widget.state.currentView;
        final initial = acc.name.isNotEmpty ? acc.name[0].toUpperCase() : 'K';
        final showComposer =
            view == TngViewType.home || view == TngViewType.chat;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: p.bgBottom,
          drawer: TngSidebarDrawer(
            state: widget.state,
            onSearchTap: () => widget.state.setView(TngViewType.search),
            onLibraryTap: () => widget.state.setView(TngViewType.library),
            onAllNotesTap: () => widget.state.setView(TngViewType.notes),
          ),
          body: TngAmbientStage(
            view: view,
            child: SafeArea(
              child: Column(
                children: [
                  // === HEADER V257 (#tng-main-header) ===
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                    child: Row(
                      children: [
                        // Nút tròn kính ≡ (44x44)
                        SpringTap(
                          onTap: () => _scaffoldKey.currentState?.openDrawer(),
                          child: LiquidPillBox(
                            width: 44,
                            height: 44,
                            child: Icon(Icons.menu_rounded,
                                color: p.textMain, size: 24),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Viên thuốc thương hiệu "TNG AI 1.0"
                        SpringTap(
                          onTap: () => widget.state.startNewChat(),
                          child: LiquidPillBox(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              'TNG AI 1.0',
                              style: TextStyle(
                                color: p.textMain,
                                fontWeight: FontWeight.w600,
                                fontSize: 16.5,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        // Cụm viên thuốc bên phải gộp Chuông + Vạch ngăn + Avatar (.tng-header-right-pill)
                        LiquidPillBox(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SpringTap(
                                onTapWithOrigin: (pos) =>
                                    showNotificationsModal(
                                        context, widget.state, pos),
                                child: SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.center,
                                    children: [
                                      Icon(
                                        Icons.notifications_none_rounded,
                                        color: p.textMain,
                                        size: 22,
                                      ),
                                      if (widget.state.unreadNotifCount > 0)
                                        Positioned(
                                          right: 0,
                                          top: 1,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4.5, vertical: 0.5),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFF3B30),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                              border: Border.all(
                                                color: p.isLight
                                                    ? Colors.white
                                                    : const Color(0xFF101422),
                                                width: 1.4,
                                              ),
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
                              ),
                              Container(
                                width: 1,
                                height: 20,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                color: p.glassBorder,
                              ),
                              SpringTap(
                                onTapWithOrigin: (pos) => showAccountQuickModal(
                                    context, widget.state, pos),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(acc.colorValue),
                                    image: acc.avatarPath != null &&
                                            File(acc.avatarPath!).existsSync()
                                        ? DecorationImage(
                                            image:
                                                FileImage(File(acc.avatarPath!)),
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
                                            fontSize: 15,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // === NỘI DUNG VIEW ĐANG MỞ ===
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      switchInCurve: Curves.easeOutCubic,
                      child: switch (view) {
                        TngViewType.search => _buildSearchView(p),
                        TngViewType.library =>
                          LibraryViewContent(state: widget.state),
                        TngViewType.notes =>
                          NotesViewContent(state: widget.state),
                        TngViewType.chat when session != null =>
                          _buildChatList(p, session),
                        _ => _buildHomeView(p, acc.name),
                      },
                    ),
                  ),

                  // === THANH NHẬP LIỆU NỔI LIQUID GLASS ===
                  if (showComposer) _buildComposer(p),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Màn hình chính chuẩn 1:1 V257 (#home) với đúng 5 chip gốc
  Widget _buildHomeView(TngPalette p, String userName) {
    final isWide = MediaQuery.of(context).size.width > 768;
    final chips = [
      _HomeChip(
        icon: Icons.auto_awesome_rounded,
        badgeGradient: const [Color(0xFF4285F4), Color(0xFF9B72CB)],
        label: 'TNG Live Mới',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => LiveScreen(state: widget.state)),
        ),
      ),
      _HomeChip(
        icon: Icons.code_rounded,
        badgeGradient: const [Color(0xFF60A5FA), Color(0xFF6366F1)],
        label: 'Viết code',
        onTap: () => _fillInput('Viết cho tôi một đoạn code html/css tạo: '),
      ),
      _HomeChip(
        icon: Icons.translate_rounded,
        badgeGradient: const [Color(0xFF38BDF8), Color(0xFF2563EB)],
        label: 'Dịch văn bản',
        onTap: () => _fillInput('Dịch sang tiếng anh: '),
      ),
      _HomeChip(
        icon: Icons.lightbulb_outline_rounded,
        badgeGradient: const [Color(0xFFFBBF24), Color(0xFFF59E0B)],
        label: 'Mẹo đời sống',
        onTap: () => _fillInput('Mẹo đời sống về: '),
      ),
      _HomeChip(
        icon: Icons.menu_book_rounded,
        badgeGradient: const [Color(0xFFF97316), Color(0xFFEF4444)],
        label: 'Học tập',
        onTap: () => _fillInput('Giúp tôi giải bài tập môn: '),
      ),
    ];

    return LayoutBuilder(
      builder: (ctx, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: (box.maxHeight - 42).clamp(0, 1200)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment:
                isWide ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              GradientGlowText(
                'Xin chào $userName!',
                textAlign: isWide ? TextAlign.center : TextAlign.left,
                style: TextStyle(
                  fontSize: isWide ? 44 : 33,
                  fontWeight: FontWeight.w600,
                  height: 1.22,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Hôm nay chúng ta sẽ làm gì?',
                textAlign: isWide ? TextAlign.center : TextAlign.left,
                style: TextStyle(
                  color: p.textSub,
                  fontSize: isWide ? 40 : 30,
                  fontWeight: FontWeight.w500,
                  height: 1.24,
                ),
              ),
              const SizedBox(height: 24),
              if (isWide)
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: chips,
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final c in chips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: c,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Trang Tìm kiếm cuộc trò chuyện chuẩn 1:1 V257 (#search-view)
  Widget _buildSearchView(TngPalette p) {
    final q = _searchQuery.trim().toLowerCase();
    final matches = widget.state.sessions.where((s) {
      if (q.isEmpty) return true;
      return s.title.toLowerCase().contains(q) ||
          s.messages.any((m) => m.text.toLowerCase().contains(q));
    }).toList();

    return ListView(
      key: const ValueKey('search_view'),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
      children: [
        Text(
          'Tìm kiếm',
          style: TextStyle(
            color: p.textMain,
            fontSize: 30,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 18),
        LiquidGlassBox(
          borderRadius: 24,
          blur: 14,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: p.textSub, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: TextStyle(color: p.textMain, fontSize: 15.5),
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm cuộc trò chuyện',
                    hintStyle: TextStyle(color: p.textSub),
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (_searchQuery.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                  child: Icon(Icons.close_rounded, color: p.textSub, size: 19),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          q.isEmpty ? 'Gần đây' : 'Kết quả (${matches.length})',
          style: TextStyle(
            color: p.textSub,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        if (matches.isEmpty)
          LiquidGlassBox(
            borderRadius: 18,
            padding: const EdgeInsets.all(20),
            child: Text(
              'Không tìm thấy cuộc trò chuyện phù hợp.',
              style: TextStyle(color: p.textSub, fontSize: 14),
            ),
          )
        else
          for (final s in matches)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SpringTap(
                pressedScale: 0.98,
                onTap: () => widget.state.openSession(s.id),
                child: LiquidGlassBox(
                  borderRadius: 16,
                  blur: 10,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textMain,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _formatShortDate(s.updatedAt),
                        style: TextStyle(color: p.textSub, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }

  String _formatShortDate(int ts) {
    final d = DateTime.fromMillisecondsSinceEpoch(ts);
    return '${d.day}/${d.month}';
  }

  /// Danh sách tin nhắn Chat (#chat)
  Widget _buildChatList(TngPalette p, ChatSession session) {
    final count = session.messages.length + (widget.state.isGenerating ? 1 : 0);
    return ListView.builder(
      key: ValueKey('chat_${session.id}'),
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
        margin: const EdgeInsets.only(bottom: 18, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: p.userBubble,
          borderRadius: BorderRadius.circular(24),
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
                height: 1.48,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiMsg(TngPalette p, ChatMessage m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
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
                const SizedBox(height: 10),
                // Thanh hành động chuẩn V257: 👍 👎 ↻ 📋 ⋮ (menu 3 chấm trong suốt)
                Row(
                  children: [
                    _msgActionBtn(
                      p,
                      m.liked
                          ? Icons.thumb_up_rounded
                          : Icons.thumb_up_outlined,
                      active: m.liked,
                      onTap: () => widget.state.toggleReaction(m.id, like: true),
                    ),
                    _msgActionBtn(
                      p,
                      m.disliked
                          ? Icons.thumb_down_rounded
                          : Icons.thumb_down_outlined,
                      active: m.disliked,
                      onTap: () =>
                          widget.state.toggleReaction(m.id, like: false),
                    ),
                    _msgActionBtn(
                      p,
                      Icons.refresh_rounded,
                      onTap: widget.state.regenerateLastReply,
                    ),
                    _msgActionBtn(
                      p,
                      Icons.copy_rounded,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: m.text));
                        showTngToast(context, 'Đã sao chép câu trả lời');
                      },
                    ),
                    SpringTap(
                      onTapWithOrigin: (pos) => _openAi3DotMenu(m, pos),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 4),
                        child: Icon(
                          Icons.more_vert_rounded,
                          size: 19,
                          color: p.textSub,
                        ),
                      ),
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
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: TngPalette.aiGradient),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4285F4).withValues(alpha: 0.35),
            blurRadius: 12,
          ),
        ],
      ),
      child:
          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 17),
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

  /// Thanh nhập liệu nổi Liquid Glass chuẩn V257 (#iw-home / #iw-chat)
  Widget _buildComposer(TngPalette p) {
    final hasText =
        _inputCtrl.text.trim().isNotEmpty || _stagedImagePath != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: AnimatedBuilder(
        animation: _borderFlowCtrl,
        builder: (_, child) {
          final shift = _borderFlowCtrl.value * 1.4 - 0.7;
          return Container(
            padding: EdgeInsets.all(_inputFocused ? 1.5 : 0.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(29.5),
              gradient: _inputFocused
                  ? LinearGradient(
                      begin: Alignment(-1.0 + shift, -0.4),
                      end: Alignment(1.0 + shift, 0.4),
                      colors: const [
                        Color(0xFF4285F4),
                        Color(0xFF9B72CB),
                        Color(0xFFD96570),
                        Color(0xFF9B72CB),
                        Color(0xFF4285F4),
                      ],
                    )
                  : null,
            ),
            child: child,
          );
        },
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
                          width: 54,
                          height: 54,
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
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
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
                focusNode: _inputFocus,
                minLines: 1,
                maxLines: 4,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _send(),
                style: TextStyle(color: p.textMain, fontSize: 15.8),
                decoration: InputDecoration(
                  hintText: 'Hỏi TNG AI',
                  hintStyle: TextStyle(color: p.textSub, fontSize: 15.8),
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  // Nút + kính mờ dập nổi 3D (36x36)
                  SpringTap(
                    onTapWithOrigin: _openAttachMenu,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.innerCard,
                        border: Border.all(color: p.glassBorder),
                      ),
                      child: Icon(Icons.add_rounded,
                          color: p.textMain, size: 21),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Chip Công cụ
                  SpringTap(
                    onTapWithOrigin: _openToolsPicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: p.innerCard,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.glassBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.tune_rounded, color: p.textSub, size: 15),
                          const SizedBox(width: 5),
                          Text(
                            'Công cụ',
                            style: TextStyle(
                              color: p.textSub,
                              fontSize: 12.8,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Nút chọn Model (xoay mũi tên mượt khi mở)
                  SpringTap(
                    onTapWithOrigin: _openModelPicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: p.innerCard,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.glassBorder),
                      ),
                      child: Row(
                        children: [
                          Text(
                            widget.state.selectedModel,
                            style: TextStyle(
                              color: p.textMain,
                              fontSize: 12.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          AnimatedRotation(
                            turns: _modelMenuOpen ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                            child: Icon(Icons.keyboard_arrow_down_rounded,
                                color: p.textSub, size: 17),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Nút Micro dập nổi 3D (36x36)
                  SpringTap(
                    onTapWithOrigin: _openVoiceSheet,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.innerCard,
                        border: Border.all(color: p.glassBorder),
                      ),
                      child: Icon(Icons.mic_none_rounded,
                          color: p.textMain, size: 19),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Cụm nút động biến hình mượt Live AI <-> Gửi
                  SpringTap(
                    onTap: hasText
                        ? _send
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LiveScreen(state: widget.state),
                              ),
                            ),
                    child: BreathingGlowCircle(
                      size: 36,
                      gradient: hasText
                          ? [p.accent, const Color(0xFF4285F4)]
                          : TngPalette.aiGradient,
                      glowColor: hasText
                          ? p.accent
                          : const Color(0xFF9B72CB),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: RotationTransition(
                            turns: Tween(begin: 0.85, end: 1.0).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Icon(
                          hasText
                              ? Icons.arrow_upward_rounded
                              : Icons.graphic_eq_rounded,
                          key: ValueKey(hasText),
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeChip extends StatelessWidget {
  final IconData icon;
  final List<Color> badgeGradient;
  final String label;
  final VoidCallback onTap;

  const _HomeChip({
    required this.icon,
    required this.badgeGradient,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = TngPalette.of(context);
    return SpringTap(
      onTap: onTap,
      child: LiquidGlassBox(
        borderRadius: 25,
        blur: 14,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TngIconBadge3D(
              icon: icon,
              gradient: badgeGradient,
              size: 24,
              iconSize: 13.5,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: p.textMain,
                fontSize: 14.2,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
