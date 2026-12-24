import 'dart:convert';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import '../models/tng_models.dart';

class AiReplyResult {
  final String text;
  final String? imageUrl;
  const AiReplyResult({required this.text, this.imageUrl});
}

class AiService {
  static final FlutterTts _tts = FlutterTts();
  static bool _ttsReady = false;

  static Future<void> speak(String text) async {
    try {
      if (!_ttsReady) {
        await _tts.setLanguage('vi-VN');
        await _tts.setSpeechRate(0.5);
        await _tts.setPitch(1.0);
        _ttsReady = true;
      }
      await _tts.stop();
      final clean = text
          .replaceAll(RegExp(r'[#*`_~>]'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (clean.isNotEmpty) {
        await _tts.speak(clean.length > 900 ? clean.substring(0, 900) : clean);
      }
    } catch (_) {}
  }

  static Future<void> stopSpeak() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  static Future<AiReplyResult> sendMessage({
    required String prompt,
    required String modelMode,
    required String? activeTool,
    required List<ChatMessage> history,
    required String userName,
    String customInstruction = '',
  }) async {
    final trimmed = prompt.trim();
    final lower = trimmed.toLowerCase();

    // 1. Tạo hình ảnh AI bằng Pollinations Image API
    if (activeTool == 'Tạo hình ảnh' ||
        lower.startsWith('vẽ ') ||
        lower.startsWith('tạo ảnh ') ||
        lower.startsWith('tạo hình ảnh ')) {
      final seed = DateTime.now().millisecondsSinceEpoch % 999999;
      final imgUrl =
          'https://image.pollinations.ai/prompt/${Uri.encodeComponent(trimmed)}?width=1024&height=1024&nologo=true&seed=$seed';
      return AiReplyResult(
        text: 'Đã khởi tạo hình ảnh theo yêu cầu: **$trimmed**',
        imageUrl: imgUrl,
      );
    }

    // 2. Xây dựng system prompt theo chế độ model & công cụ
    final modeHint = switch (modelMode) {
      'Nhanh' => 'Trả lời ngắn gọn, súc tích, đi thẳng vào trọng tâm.',
      'Tư duy' => 'Phân tích từng bước rõ ràng, lập luận chặt chẽ và nêu kết luận cuối cùng.',
      'TNG AI Ultra' => 'Phân tích chuyên sâu ở cấp độ chuyên gia, đưa ví dụ cụ thể và gợi ý tối ưu.',
      _ => 'Giải thích rõ ràng, mạch lạc, có cấu trúc đẹp bằng Markdown.',
    };

    final toolHint = switch (activeTool) {
      'Tạo báo cáo' => 'Hãy trình bày thành một báo cáo học thuật/chuyên nghiệp có tiêu đề, mục tiêu, phân tích và kết luận.',
      'Học có hướng dẫn' => 'Hãy đóng vai gia sư tận tâm, chia nhỏ kiến thức thành các chặng dễ hiểu kèm câu hỏi ôn tập.',
      'Tạo bài trình chiếu' => 'Hãy chia nội dung thành 5–6 slide ngắn gọn (Slide 1 đến Slide 6) để thuyết trình.',
      'Viết code' => 'Hãy viết mã nguồn sạch, chú thích rõ ràng trong khối code Markdown và hướng dẫn cách chạy.',
      _ => '',
    };

    final sysPrompt = [
      'Bạn là TNG AI 1.0 — Siêu Trợ Lý Ảo do Admin Trần Giàu phát triển.',
      'Người dùng hiện tại: $userName.',
      'Luôn trả lời bằng tiếng Việt tự nhiên, thông minh, lịch sự và chính xác.',
      modeHint,
      if (toolHint.isNotEmpty) toolHint,
      if (customInstruction.trim().isNotEmpty)
        'Chỉ dẫn cá nhân người dùng yêu cầu: $customInstruction',
    ].join(' ');

    final apiMessages = <Map<String, String>>[
      {'role': 'system', 'content': sysPrompt},
    ];
    final recent = history.length > 8 ? history.sublist(history.length - 8) : history;
    for (final m in recent) {
      if (m.text.trim().isNotEmpty) {
        apiMessages.add({
          'role': m.isUser ? 'user' : 'assistant',
          'content': m.text,
        });
      }
    }
    apiMessages.add({'role': 'user', 'content': trimmed});

    // 3. Gọi API LLM chính (Pollinations OpenAI-compatible)
    try {
      final resp = await http
          .post(
            Uri.parse('https://text.pollinations.ai/openai'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': 'openai',
              'messages': apiMessages,
              'temperature': modelMode == 'Tư duy' ? 0.35 : 0.65,
            }),
          )
          .timeout(const Duration(seconds: 25));

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
        final content = decoded?['choices']?[0]?['message']?['content'];
        if (content is String && content.trim().isNotEmpty) {
          return AiReplyResult(text: content.trim());
        }
      }
    } catch (_) {}

    // 4. Fallback 1: GET Pollinations text endpoint
    try {
      final url = Uri.parse(
        'https://text.pollinations.ai/prompt/${Uri.encodeComponent('$sysPrompt\n\nCâu hỏi: $trimmed')}',
      );
      final resp = await http.get(url).timeout(const Duration(seconds: 18));
      if (resp.statusCode == 200) {
        final txt = utf8.decode(resp.bodyBytes).trim();
        if (txt.isNotEmpty) {
          return AiReplyResult(text: txt);
        }
      }
    } catch (_) {}

    // 5. Fallback 2: Wikipedia tiếng Việt
    try {
      final searchUrl = Uri.parse(
        'https://vi.wikipedia.org/w/api.php?action=query&list=search&srsearch=${Uri.encodeComponent(trimmed)}&utf8=&format=json',
      );
      final sResp = await http.get(searchUrl).timeout(const Duration(seconds: 8));
      if (sResp.statusCode == 200) {
        final sData = jsonDecode(utf8.decode(sResp.bodyBytes));
        final list = sData?['query']?['search'];
        if (list is List && list.isNotEmpty) {
          final topTitle = (list[0]['title'] ?? '').toString();
          if (topTitle.isNotEmpty) {
            final sumUrl = Uri.parse(
              'https://vi.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(topTitle)}',
            );
            final sumResp = await http.get(sumUrl).timeout(const Duration(seconds: 8));
            if (sumResp.statusCode == 200) {
              final sumJson = jsonDecode(utf8.decode(sumResp.bodyBytes));
              final extract = (sumJson['extract'] ?? '').toString().trim();
              if (extract.isNotEmpty) {
                return AiReplyResult(
                  text: '### $topTitle\n\n$extract\n\n*(Tra cứu nhanh từ Wikipedia tiếng Việt)*',
                );
              }
            }
          }
        }
      }
    } catch (_) {}

    // 6. Fallback nội bộ thông minh khi offline hoàn toàn
    if (lower.contains('xin chào') || lower.contains('hello') || lower.contains('hi')) {
      return AiReplyResult(
        text: 'Xin chào **$userName**! Mình là **TNG AI 1.0** (phiên bản Flutter GPU). Bạn cần mình hỗ trợ học tập, lập trình, tạo ảnh hay giải đáp kiến thức nào hôm nay?',
      );
    }
    if (lower.contains('ai tạo ra bạn') || lower.contains('bạn là ai')) {
      return const AiReplyResult(
        text: 'Mình là **TNG AI 1.0** — Siêu Trợ Lý Ảo được phát triển bởi **Admin Trần Giàu**, chạy trên lõi Flutter thuần GPU mượt mà.',
      );
    }
    return const AiReplyResult(
      text: 'Hiện không kết nối được máy chủ AI trực tuyến. Vui lòng kiểm tra kết nối Internet và nhấn **Tạo lại** để thử lại nhé!',
    );
  }
}
