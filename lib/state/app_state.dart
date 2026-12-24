import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tng_models.dart';
import '../services/ai_service.dart';

class AppState extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool ready = false;

  bool isLightMode = false;
  String selectedModel = 'Pro';
  String? activeTool;
  String userTier = 'Basic';
  String customInstruction = '';
  bool isGenerating = false;

  List<TngAccount> accounts = [];
  List<ChatSession> sessions = [];
  String? currentSessionId;
  List<NoteItem> notes = [];
  List<MailLetter> letters = [];
  List<NotifItem> notifications = [];
  List<ScheduledRoutine> routines = [];
  Map<String, String> privacyPerms = {
    'Vị trí': 'Hỏi mỗi lần',
    'Micro': 'Khi dùng ứng dụng',
    'Camera': 'Khi dùng ứng dụng',
    'Thông báo': 'Luôn cho phép',
    'Bộ nhớ cục bộ': 'Luôn cho phép',
  };

  TngAccount get activeAccount =>
      accounts.firstWhere((a) => a.active, orElse: () => accounts.first);

  ChatSession? get currentSession {
    if (currentSessionId == null) return null;
    for (final s in sessions) {
      if (s.id == currentSessionId) return s;
    }
    return null;
  }

  int get unreadMailCount => letters.where((l) => !l.isRead).length;
  int get unreadNotifCount => notifications.where((n) => !n.isRead).length;

  List<String> get galleryImages {
    final urls = <String>[];
    for (final s in sessions) {
      for (final m in s.messages) {
        if (m.imageUrl != null && m.imageUrl!.isNotEmpty) {
          urls.add(m.imageUrl!);
        } else if (m.localImagePath != null && m.localImagePath!.isNotEmpty) {
          urls.add('file://${m.localImagePath!}');
        }
      }
    }
    return urls.reversed.toList();
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    isLightMode = (_prefs.getString('tng_theme') ?? 'dark') == 'light';
    selectedModel = _prefs.getString('tng_model') ?? 'Pro';
    userTier = _prefs.getString('tng_tier') ?? 'Basic';
    customInstruction = _prefs.getString('tng_instruction') ?? '';

    final rawAcc = _prefs.getString('tng_accounts');
    if (rawAcc != null && rawAcc.isNotEmpty) {
      try {
        final list = jsonDecode(rawAcc) as List;
        accounts = list
            .whereType<Map<String, dynamic>>()
            .map(TngAccount.fromJson)
            .toList();
      } catch (_) {}
    }
    if (accounts.isEmpty) {
      accounts = [
        TngAccount(
          id: _gen6DigitId(),
          name: 'Khách',
          email: 'guest@tngai.pro',
          colorValue: 0xFFD93025,
          active: true,
        ),
      ];
      await _saveAccounts();
    } else if (!accounts.any((a) => a.active)) {
      accounts[0] = accounts[0].copyWith(active: true);
    }

    await _loadUserScopedData();
    ready = true;
    notifyListeners();
  }

  String _gen6DigitId() {
    final rng = Random();
    String id;
    do {
      id = (100000 + rng.nextInt(900000)).toString();
    } while (accounts.any((a) => a.id == id));
    return id;
  }

  String get _uid => activeAccount.id;

  Future<void> _loadUserScopedData() async {
    sessions = _readList('tng_sess_$_uid', ChatSession.fromJson);
    notes = _readList('tng_notes_$_uid', NoteItem.fromJson);
    letters = _readList('tng_mail_$_uid', MailLetter.fromJson);
    notifications = _readList('tng_notif_$_uid', NotifItem.fromJson);
    routines = _readList('tng_routines_$_uid', ScheduledRoutine.fromJson);
    currentSessionId = null;

    if (letters.isEmpty) {
      letters = [
        const MailLetter(
          id: 'welcome_flutter_1',
          title: 'Chào mừng đến với TNG AI 1.0 Native GPU',
          body:
              'Chúc mừng bạn đã nâng cấp TNG AI sang phiên bản Flutter (Dart) thuần GPU!\n\n'
              'Toàn bộ giao diện Liquid Glass iOS 27, hiệu ứng lò xo bung/thu 0.02 ↔ 1, thanh bên kính mờ, Hòm thư, Sổ ghi chú và Trợ lý AI trực tuyến đều được vẽ trực tiếp bằng GPU giúp vận hành mượt mà 60–120fps trên điện thoại.',
          footer: 'Thân ái, Admin Trần Giàu',
          timeLabel: 'HÔM NAY',
          icon: '✨',
          colorStart: 0xFF1F4B99,
          colorEnd: 0xFF6B3FA0,
          isRead: false,
        ),
        const MailLetter(
          id: 'tips_tng_2',
          title: 'Mẹo dùng nhanh TNG AI trên di động',
          body:
              '• Chọn 4 chế độ thông minh (Nhanh, Tư duy, Pro, Ultra) ngay trên thanh nhập liệu.\n'
              '• Chọn công cụ Tạo hình ảnh để vẽ tranh AI độ phân giải 1024×1024.\n'
              '• Nhấn TNG Live để kích hoạt quả cầu ánh sáng GPU toàn màn hình.\n'
              '• Vuốt trái trên thẻ thư hoặc thông báo để xóa nhanh.',
          footer: 'Đội ngũ TNG AI 1.0',
          timeLabel: 'HỆ THỐNG',
          icon: '🚀',
          colorStart: 0xFF0E6BA8,
          colorEnd: 0xFF16A085,
          isRead: false,
        ),
      ];
      await _saveLetters();
    }

    if (notifications.isEmpty) {
      notifications = [
        const NotifItem(
          id: 'notif_welcome',
          title: 'TNG AI 1.0 Flutter đã sẵn sàng',
          body: 'Động cơ đồ họa GPU 120fps và kính mờ Liquid Glass đã được kích hoạt.',
          timeLabel: 'Vừa xong',
          category: 'system',
          isRead: false,
        ),
      ];
      await _saveNotifications();
    }
  }

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAccounts() => _prefs.setString(
        'tng_accounts',
        jsonEncode(accounts.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveSessions() => _prefs.setString(
        'tng_sess_$_uid',
        jsonEncode(sessions.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveNotes() => _prefs.setString(
        'tng_notes_$_uid',
        jsonEncode(notes.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveLetters() => _prefs.setString(
        'tng_mail_$_uid',
        jsonEncode(letters.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveNotifications() => _prefs.setString(
        'tng_notif_$_uid',
        jsonEncode(notifications.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveRoutines() => _prefs.setString(
        'tng_routines_$_uid',
        jsonEncode(routines.map((e) => e.toJson()).toList()),
      );

  // Theme / Model / Tool / Tier / Instruction
  Future<void> setLightMode(bool light) async {
    isLightMode = light;
    await _prefs.setString('tng_theme', light ? 'light' : 'dark');
    notifyListeners();
  }

  Future<void> setModel(String mode) async {
    selectedModel = mode;
    await _prefs.setString('tng_model', mode);
    notifyListeners();
  }

  void setActiveTool(String? tool) {
    activeTool = tool;
    notifyListeners();
  }

  Future<void> setUserTier(String tier) async {
    userTier = tier;
    await _prefs.setString('tng_tier', tier);
    pushNotification(
      'Nâng cấp gói $tier thành công',
      'Tài khoản ${activeAccount.name} hiện đang sử dụng đặc quyền $tier.',
    );
    notifyListeners();
  }

  Future<void> setCustomInstruction(String text) async {
    customInstruction = text;
    await _prefs.setString('tng_instruction', text);
    notifyListeners();
  }

  void setPrivacyPerm(String key, String value) {
    privacyPerms[key] = value;
    notifyListeners();
  }

  // Accounts
  Future<void> updateActiveAccount(TngAccount Function(TngAccount) updater) async {
    final idx = accounts.indexWhere((a) => a.active);
    if (idx == -1) return;
    accounts[idx] = updater(accounts[idx]);
    await _saveAccounts();
    notifyListeners();
  }

  Future<void> addAccount(String name, String email) async {
    const palette = [0xFF007AFF, 0xFF34C759, 0xFFAF52DE, 0xFFFF9500, 0xFFFF3B30];
    final next = TngAccount(
      id: _gen6DigitId(),
      name: name.trim().isEmpty ? 'Người dùng mới' : name.trim(),
      email: email.trim().isEmpty ? 'user@tngai.pro' : email.trim(),
      colorValue: palette[accounts.length % palette.length],
      active: true,
    );
    accounts = accounts.map((a) => a.copyWith(active: false)).toList()..add(next);
    await _saveAccounts();
    await _loadUserScopedData();
    notifyListeners();
  }

  Future<void> switchAccount(String id) async {
    accounts = accounts.map((a) => a.copyWith(active: a.id == id)).toList();
    await _saveAccounts();
    await _loadUserScopedData();
    notifyListeners();
  }

  Future<void> deleteAccount(String id) async {
    if (accounts.length <= 1) return;
    final wasActive = accounts.any((a) => a.id == id && a.active);
    accounts.removeWhere((a) => a.id == id);
    if (wasActive && accounts.isNotEmpty) {
      accounts[0] = accounts[0].copyWith(active: true);
    }
    await _saveAccounts();
    await _loadUserScopedData();
    notifyListeners();
  }

  Future<void> logoutToGuest() async {
    accounts = [
      TngAccount(
        id: _gen6DigitId(),
        name: 'Khách',
        email: 'guest@tngai.pro',
        colorValue: 0xFFD93025,
        active: true,
      ),
    ];
    await _saveAccounts();
    await _loadUserScopedData();
    notifyListeners();
  }

  // Chat sessions
  void startNewChat() {
    currentSessionId = null;
    notifyListeners();
  }

  void openSession(String id) {
    currentSessionId = id;
    notifyListeners();
  }

  Future<void> togglePinSession(String id) async {
    final i = sessions.indexWhere((s) => s.id == id);
    if (i == -1) return;
    sessions[i] = sessions[i].copyWith(pinned: !sessions[i].pinned);
    _sortSessions();
    await _saveSessions();
    notifyListeners();
  }

  Future<void> renameSession(String id, String newTitle) async {
    final i = sessions.indexWhere((s) => s.id == id);
    if (i == -1 || newTitle.trim().isEmpty) return;
    sessions[i] = sessions[i].copyWith(title: newTitle.trim());
    await _saveSessions();
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    sessions.removeWhere((s) => s.id == id);
    if (currentSessionId == id) currentSessionId = null;
    await _saveSessions();
    notifyListeners();
  }

  void _sortSessions() {
    sessions.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  Future<void> sendChatPrompt(String rawPrompt, {String? attachedImagePath}) async {
    final prompt = rawPrompt.trim();
    if ((prompt.isEmpty && attachedImagePath == null) || isGenerating) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final userMsg = ChatMessage(
      id: 'u_$now',
      isUser: true,
      text: prompt.isEmpty ? 'Hãy phân tích hình ảnh này giúp tôi.' : prompt,
      localImagePath: attachedImagePath,
      timestamp: now,
    );

    if (currentSessionId == null) {
      final sid = 'sess_$now';
      final title = userMsg.text.length > 36
          ? '${userMsg.text.substring(0, 36)}...'
          : userMsg.text;
      sessions.insert(
        0,
        ChatSession(
          id: sid,
          title: title,
          updatedAt: now,
          messages: [userMsg],
        ),
      );
      currentSessionId = sid;
    } else {
      final idx = sessions.indexWhere((s) => s.id == currentSessionId);
      if (idx != -1) {
        final updatedMsgs = [...sessions[idx].messages, userMsg];
        sessions[idx] = sessions[idx].copyWith(
          messages: updatedMsgs,
          updatedAt: now,
        );
      }
    }
    _sortSessions();
    isGenerating = true;
    notifyListeners();
    await _saveSessions();

    final targetSessionId = currentSessionId!;
    final curMsgs = currentSession?.messages ?? [];
    final historyBefore = curMsgs.length > 1
        ? curMsgs.sublist(0, curMsgs.length - 1)
        : <ChatMessage>[];

    final reply = await AiService.sendMessage(
      prompt: userMsg.text,
      modelMode: selectedModel,
      activeTool: activeTool,
      history: historyBefore,
      userName: activeAccount.name,
      customInstruction: customInstruction,
    );

    final aiMsg = ChatMessage(
      id: 'a_${DateTime.now().millisecondsSinceEpoch}',
      isUser: false,
      text: reply.text,
      imageUrl: reply.imageUrl,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    final idx = sessions.indexWhere((s) => s.id == targetSessionId);
    if (idx != -1) {
      sessions[idx] = sessions[idx].copyWith(
        messages: [...sessions[idx].messages, aiMsg],
        updatedAt: aiMsg.timestamp,
      );
    }
    isGenerating = false;
    await _saveSessions();
    notifyListeners();
  }

  Future<void> regenerateLastReply() async {
    final s = currentSession;
    if (s == null || s.messages.isEmpty || isGenerating) return;
    final msgs = [...s.messages];
    if (!msgs.last.isUser) msgs.removeLast();
    if (msgs.isEmpty) return;
    final lastUser = msgs.removeLast();
    final idx = sessions.indexWhere((x) => x.id == s.id);
    if (idx != -1) {
      sessions[idx] = sessions[idx].copyWith(messages: msgs);
    }
    await sendChatPrompt(lastUser.text, attachedImagePath: lastUser.localImagePath);
  }

  Future<void> toggleReaction(String msgId, {required bool like}) async {
    final s = currentSession;
    if (s == null) return;
    final idx = sessions.indexWhere((x) => x.id == s.id);
    if (idx == -1) return;
    final nextMsgs = s.messages.map((m) {
      if (m.id != msgId) return m;
      return like
          ? m.copyWith(liked: !m.liked, disliked: false)
          : m.copyWith(disliked: !m.disliked, liked: false);
    }).toList();
    sessions[idx] = s.copyWith(messages: nextMsgs);
    await _saveSessions();
    notifyListeners();
  }

  // Notes
  Future<void> saveNote({String? id, required String title, required String content}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final cleanTitle = title.trim().isEmpty ? 'Ghi chú chưa đặt tên' : title.trim();
    if (id != null) {
      final i = notes.indexWhere((n) => n.id == id);
      if (i != -1) {
        notes[i] = notes[i].copyWith(
          title: cleanTitle,
          content: content,
          updatedAt: now,
        );
      }
    } else {
      notes.insert(
        0,
        NoteItem(
          id: 'note_$now',
          title: cleanTitle,
          content: content,
          updatedAt: now,
        ),
      );
    }
    _sortNotes();
    await _saveNotes();
    notifyListeners();
  }

  Future<void> togglePinNote(String id) async {
    final i = notes.indexWhere((n) => n.id == id);
    if (i == -1) return;
    notes[i] = notes[i].copyWith(pinned: !notes[i].pinned);
    _sortNotes();
    await _saveNotes();
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    notes.removeWhere((n) => n.id == id);
    await _saveNotes();
    notifyListeners();
  }

  void _sortNotes() {
    notes.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
  }

  // Mailbox & Notifications
  Future<void> markMailRead(String id) async {
    final i = letters.indexWhere((l) => l.id == id);
    if (i == -1 || letters[i].isRead) return;
    letters[i] = letters[i].copyWith(isRead: true);
    await _saveLetters();
    notifyListeners();
  }

  Future<void> deleteMails(Set<String> ids) async {
    letters.removeWhere((l) => ids.contains(l.id));
    await _saveLetters();
    notifyListeners();
  }

  Future<void> pushNotification(String title, String body, {String category = 'system'}) async {
    notifications.insert(
      0,
      NotifItem(
        id: 'nt_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        timeLabel: 'Vừa xong',
        category: category,
        isRead: false,
      ),
    );
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> markAllNotifsRead() async {
    notifications = notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> deleteNotifs(Set<String> ids) async {
    notifications.removeWhere((n) => ids.contains(n.id));
    await _saveNotifications();
    notifyListeners();
  }

  // Routines
  Future<void> addRoutine(String name, String repeat, String timeStr) async {
    routines.insert(
      0,
      ScheduledRoutine(
        id: 'rt_${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        repeat: repeat,
        timeStr: timeStr,
      ),
    );
    await _saveRoutines();
    await pushNotification('Đã lên lịch mới', '$name ($repeat - $timeStr)', category: 'routine');
    notifyListeners();
  }

  Future<void> toggleRoutine(String id) async {
    final i = routines.indexWhere((r) => r.id == id);
    if (i == -1) return;
    routines[i] = routines[i].copyWith(enabled: !routines[i].enabled);
    await _saveRoutines();
    notifyListeners();
  }

  Future<void> deleteRoutine(String id) async {
    routines.removeWhere((r) => r.id == id);
    await _saveRoutines();
    notifyListeners();
  }
}
