import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tng_models.dart';
import '../services/ai_service.dart';
import '../theme/tng_theme.dart';

class AppState extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool ready = false;

  bool isLightMode = false;
  String selectedModel = 'Pro';
  String? activeTool;
  String userTier = 'Basic';
  String customInstruction = '';
  bool personalIntelligenceEnabled = true;
  bool isGenerating = false;

  TngViewType currentView = TngViewType.home;

  List<TngAccount> accounts = [];
  List<ChatSession> sessions = [];
  String? currentSessionId;
  List<NoteItem> notes = [];
  List<MailLetter> letters = [];
  List<NotifItem> notifications = [];
  List<ScheduledRoutine> routines = [];
  List<Map<String, String>> activityLogs = [];
  List<Map<String, String>> publicLinks = [];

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

  void setView(TngViewType view) {
    currentView = view;
    notifyListeners();
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    isLightMode = (_prefs.getString('tng_theme') ?? 'dark') == 'light';
    selectedModel = _prefs.getString('tng_model') ?? 'Pro';
    userTier = _prefs.getString('tng_tier') ?? 'Basic';
    customInstruction = _prefs.getString('tng_instruction') ?? '';
    personalIntelligenceEnabled = _prefs.getBool('tng_personal_intel') ?? true;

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

  String _nowStamp() {
    final n = DateTime.now();
    String pad(int v) => v.toString().padLeft(2, '0');
    return '${pad(n.hour)}:${pad(n.minute)} • ${pad(n.day)}/${pad(n.month)}/${n.year}';
  }

  Future<void> _loadUserScopedData() async {
    sessions = _readList('tng_sessions_$_uid', ChatSession.fromJson);
    notes = _readList('tng_notes_$_uid', NoteItem.fromJson);
    letters = _readList('tng_letters_$_uid', MailLetter.fromJson);
    notifications = _readList('tng_notifs_$_uid', NotifItem.fromJson);
    routines = _readList('tng_routines_$_uid', ScheduledRoutine.fromJson);
    activityLogs = _readStringMapList('tng_activity_$_uid');
    publicLinks = _readStringMapList('tng_publinks_$_uid');

    if (activityLogs.isEmpty) {
      activityLogs = [
        {
          'title': 'Phiên đăng nhập hiện tại',
          'detail': 'Tài khoản ${activeAccount.name} (ID ${activeAccount.id}) • TNG AI 1.0 Android',
          'time': _nowStamp(),
          'type': 'current',
        },
      ];
      await _saveActivityLogs();
    }

    if (letters.isEmpty) {
      letters = [
        const MailLetter(
          id: 'welcome_v257',
          title: 'Chào mừng đến với TNG AI 1.0 V257',
          body:
              'Xin chào bạn!\n\nBạn đang trải nghiệm phiên bản TNG AI 1.0 Flutter GPU V257 — thiết kế đồng bộ 1:1 theo giao diện kính mờ Liquid Glass iOS 27 với toàn bộ menu 3 chấm trong suốt mượt 120fps.\n\nKhám phá ngay TNG AI Live, Sổ ghi chú, Thư viện, Thời tiết – Lịch – Đồng hồ và hệ thống 4 chế độ thông minh.',
          footer: 'Trân trọng,\nĐội ngũ TNG AI',
          timeLabel: 'Hôm nay',
          icon: '✨',
          colorStart: 0xFF1D4ED8,
          colorEnd: 0xFF7C3AED,
          isRead: false,
        ),
        const MailLetter(
          id: 'tips_v257',
          title: 'Mẹo dùng chế độ Tư duy & Pro',
          body:
              'Bạn có thể chuyển nhanh giữa 4 chế độ (Nhanh, Tư duy, Pro, TNG AI Ultra) ngay trên thanh nhập liệu.\n\nNhấn nút + để đính kèm tệp/ảnh, nút Công cụ để mở Canvas, Deep Research, Tạo hình ảnh, Tạo nhạc hoặc bật Trí thông minh cá nhân.',
          footer: 'TNG AI Team',
          timeLabel: 'Hôm qua',
          icon: '🚀',
          colorStart: 0xFF0F766E,
          colorEnd: 0xFF2563EB,
          isRead: true,
        ),
      ];
      await _saveLetters();
    }

    if (notifications.isEmpty) {
      notifications = [
        const NotifItem(
          id: 'n_welcome',
          title: 'TNG AI 1.0 V257 đã sẵn sàng',
          body: 'Giao diện Liquid Glass 1:1 và các menu 3 chấm trong suốt GPU đã kích hoạt.',
          timeLabel: 'Vừa xong',
          category: 'system',
          isRead: false,
        ),
      ];
      await _saveNotifications();
    }

    currentSessionId = null;
    currentView = TngViewType.home;
  }

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.whereType<Map<String, dynamic>>().map(fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  List<Map<String, String>> _readStringMapList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v.toString())))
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
        'tng_sessions_$_uid',
        jsonEncode(sessions.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveNotes() => _prefs.setString(
        'tng_notes_$_uid',
        jsonEncode(notes.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveLetters() => _prefs.setString(
        'tng_letters_$_uid',
        jsonEncode(letters.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveNotifications() => _prefs.setString(
        'tng_notifs_$_uid',
        jsonEncode(notifications.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveRoutines() => _prefs.setString(
        'tng_routines_$_uid',
        jsonEncode(routines.map((e) => e.toJson()).toList()),
      );
  Future<void> _saveActivityLogs() =>
      _prefs.setString('tng_activity_$_uid', jsonEncode(activityLogs));
  Future<void> _savePublicLinks() =>
      _prefs.setString('tng_publinks_$_uid', jsonEncode(publicLinks));

  Future<void> logActivity(String title, String detail, {String type = 'info'}) async {
    activityLogs.insert(0, {
      'title': title,
      'detail': detail,
      'time': _nowStamp(),
      'type': type,
    });
    if (activityLogs.length > 40) {
      activityLogs = activityLogs.sublist(0, 40);
    }
    await _saveActivityLogs();
    notifyListeners();
  }

  Future<String> createPublicLink(ChatSession s) async {
    final slug = s.id.replaceAll('sess_', '');
    final url = 'https://tng.ai/share/$slug';
    publicLinks.removeWhere((e) => e['url'] == url);
    publicLinks.insert(0, {
      'title': s.title,
      'url': url,
      'time': _nowStamp(),
    });
    await _savePublicLinks();
    await logActivity('Tạo liên kết công khai', s.title);
    notifyListeners();
    return url;
  }

  Future<void> removePublicLink(String url) async {
    publicLinks.removeWhere((e) => e['url'] == url);
    await _savePublicLinks();
    notifyListeners();
  }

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

  Future<void> setPersonalIntelligence(bool enabled) async {
    personalIntelligenceEnabled = enabled;
    await _prefs.setBool('tng_personal_intel', enabled);
    notifyListeners();
  }

  Future<void> setUserTier(String tier) async {
    userTier = tier;
    await _prefs.setString('tng_tier', tier);
    await pushNotification(
      'Nâng cấp gói $tier thành công',
      'Tài khoản ${activeAccount.name} hiện đang sử dụng đặc quyền $tier.',
    );
    await logActivity('Cập nhật gói thuê bao', 'Chuyển sang gói $tier');
    notifyListeners();
  }

  Future<void> setCustomInstruction(String text) async {
    customInstruction = text;
    await _prefs.setString('tng_instruction', text);
    await logActivity('Cập nhật Trí thông minh cá nhân', text.isEmpty ? 'Đã xóa chỉ dẫn' : text);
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
    currentView = TngViewType.home;
    notifyListeners();
  }

  void openSession(String id) {
    currentSessionId = id;
    currentView = TngViewType.chat;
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
    if (currentSessionId == id) {
      currentSessionId = null;
      if (currentView == TngViewType.chat) currentView = TngViewType.home;
    }
    await _saveSessions();
    notifyListeners();
  }

  Future<void> deleteMessage(String msgId) async {
    final s = currentSession;
    if (s == null) return;
    final idx = sessions.indexWhere((x) => x.id == s.id);
    if (idx == -1) return;
    final nextMsgs = s.messages.where((m) => m.id != msgId).toList();
    if (nextMsgs.isEmpty) {
      await deleteSession(s.id);
      return;
    }
    sessions[idx] = s.copyWith(messages: nextMsgs);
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
    currentView = TngViewType.chat;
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
      customInstruction: personalIntelligenceEnabled ? customInstruction : '',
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

  Future<void> renameNote(String id, String newTitle) async {
    final i = notes.indexWhere((n) => n.id == id);
    if (i == -1 || newTitle.trim().isEmpty) return;
    notes[i] = notes[i].copyWith(
      title: newTitle.trim(),
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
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

  Future<void> updateRoutine(String id, String name, String repeat, String timeStr) async {
    final i = routines.indexWhere((r) => r.id == id);
    if (i == -1) return;
    routines[i] = ScheduledRoutine(
      id: routines[i].id,
      name: name.trim().isEmpty ? routines[i].name : name.trim(),
      repeat: repeat,
      timeStr: timeStr,
      enabled: routines[i].enabled,
    );
    await _saveRoutines();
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
