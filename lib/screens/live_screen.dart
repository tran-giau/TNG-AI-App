import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../state/app_state.dart';
import '../theme/tng_theme.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/siri_orb_painter.dart';

class LiveScreen extends StatefulWidget {
  final AppState state;
  const LiveScreen({super.key, required this.state});

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  final TextEditingController _ctrl = TextEditingController();
  String _statusText = 'TNG AI Live đã sẵn sàng.\nNhập hoặc gửi câu hỏi để trò chuyện trực tiếp!';
  bool _busy = false;
  bool _muted = false;

  @override
  void dispose() {
    AiService.stopSpeak();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _askLive() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty || _busy) return;
    _ctrl.clear();
    setState(() {
      _busy = true;
      _statusText = 'Đang suy nghĩ...';
    });
    final res = await AiService.sendMessage(
      prompt: q,
      modelMode: 'Nhanh',
      activeTool: null,
      history: const [],
      userName: widget.state.activeAccount.name,
      customInstruction: 'Trả lời ngắn gọn tự nhiên như đang đối thoại trực tiếp.',
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _statusText = res.text;
    });
    if (!_muted) {
      await AiService.speak(res.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060811),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const Text(
                    'TNG AI Live',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      _muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                      color: Colors.white70,
                    ),
                    onPressed: () {
                      setState(() => _muted = !_muted);
                      if (_muted) AiService.stopSpeak();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SiriOrbWidget(activePulse: true, size: _busy ? 265 : 230),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: SingleChildScrollView(
                  child: Text(
                    _statusText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xE6FFFFFF),
                      fontSize: 16,
                      height: 1.55,
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: LiquidGlassBox(
                borderRadius: 999,
                tintColor: const Color(0xB0161925),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => _askLive(),
                        decoration: const InputDecoration(
                          hintText: 'Nói chuyện với TNG Live...',
                          hintStyle: TextStyle(color: Colors.white54),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    SpringTap(
                      onTap: _askLive,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: TngPalette.aiGradient),
                        ),
                        child: Icon(
                          _busy ? Icons.hourglass_top_rounded : Icons.arrow_upward_rounded,
                          color: Colors.white,
                          size: 20,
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
    );
  }
}
