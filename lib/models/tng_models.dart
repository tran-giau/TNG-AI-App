class LinkedItem {
  final String id;
  final String name;
  final String detail;

  const LinkedItem({
    required this.id,
    required this.name,
    required this.detail,
  });

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'detail': detail};

  factory LinkedItem.fromJson(Map<String, dynamic> j) => LinkedItem(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        detail: (j['detail'] ?? '').toString(),
      );
}

class TngAccount {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String dob;
  final String realName;
  final int colorValue;
  final String? avatarPath;
  final bool active;
  final List<LinkedItem> recovery;
  final List<LinkedItem> thirdParty;
  final List<LinkedItem> childAcc;
  final List<LinkedItem> address;

  const TngAccount({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.gender = '',
    this.dob = '',
    this.realName = '',
    this.colorValue = 0xFFD93025,
    this.avatarPath,
    this.active = false,
    this.recovery = const [],
    this.thirdParty = const [],
    this.childAcc = const [],
    this.address = const [],
  });

  TngAccount copyWith({
    String? name,
    String? email,
    String? phone,
    String? gender,
    String? dob,
    String? realName,
    int? colorValue,
    String? avatarPath,
    bool clearAvatar = false,
    bool? active,
    List<LinkedItem>? recovery,
    List<LinkedItem>? thirdParty,
    List<LinkedItem>? childAcc,
    List<LinkedItem>? address,
  }) {
    return TngAccount(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      realName: realName ?? this.realName,
      colorValue: colorValue ?? this.colorValue,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      active: active ?? this.active,
      recovery: recovery ?? this.recovery,
      thirdParty: thirdParty ?? this.thirdParty,
      childAcc: childAcc ?? this.childAcc,
      address: address ?? this.address,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'gender': gender,
        'dob': dob,
        'realName': realName,
        'colorValue': colorValue,
        'avatarPath': avatarPath,
        'active': active,
        'recovery': recovery.map((e) => e.toJson()).toList(),
        'thirdParty': thirdParty.map((e) => e.toJson()).toList(),
        'childAcc': childAcc.map((e) => e.toJson()).toList(),
        'address': address.map((e) => e.toJson()).toList(),
      };

  factory TngAccount.fromJson(Map<String, dynamic> j) {
    List<LinkedItem> parseList(dynamic raw) {
      if (raw is List) {
        return raw
            .whereType<Map<String, dynamic>>()
            .map(LinkedItem.fromJson)
            .toList();
      }
      return const [];
    }

    return TngAccount(
      id: (j['id'] ?? '100001').toString(),
      name: (j['name'] ?? 'Khách').toString(),
      email: (j['email'] ?? 'guest@tngai.pro').toString(),
      phone: (j['phone'] ?? '').toString(),
      gender: (j['gender'] ?? '').toString(),
      dob: (j['dob'] ?? '').toString(),
      realName: (j['realName'] ?? '').toString(),
      colorValue: (j['colorValue'] is int) ? j['colorValue'] as int : 0xFFD93025,
      avatarPath: j['avatarPath'] as String?,
      active: j['active'] == true,
      recovery: parseList(j['recovery']),
      thirdParty: parseList(j['thirdParty']),
      childAcc: parseList(j['childAcc']),
      address: parseList(j['address']),
    );
  }
}

class ChatMessage {
  final String id;
  final bool isUser;
  final String text;
  final String? imageUrl;
  final String? localImagePath;
  final int timestamp;
  final bool liked;
  final bool disliked;

  const ChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    this.imageUrl,
    this.localImagePath,
    required this.timestamp,
    this.liked = false,
    this.disliked = false,
  });

  ChatMessage copyWith({
    String? text,
    String? imageUrl,
    bool? liked,
    bool? disliked,
  }) =>
      ChatMessage(
        id: id,
        isUser: isUser,
        text: text ?? this.text,
        imageUrl: imageUrl ?? this.imageUrl,
        localImagePath: localImagePath,
        timestamp: timestamp,
        liked: liked ?? this.liked,
        disliked: disliked ?? this.disliked,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUser': isUser,
        'text': text,
        'imageUrl': imageUrl,
        'localImagePath': localImagePath,
        'timestamp': timestamp,
        'liked': liked,
        'disliked': disliked,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: (j['id'] ?? '').toString(),
        isUser: j['isUser'] == true,
        text: (j['text'] ?? '').toString(),
        imageUrl: j['imageUrl'] as String?,
        localImagePath: j['localImagePath'] as String?,
        timestamp: (j['timestamp'] is int)
            ? j['timestamp'] as int
            : DateTime.now().millisecondsSinceEpoch,
        liked: j['liked'] == true,
        disliked: j['disliked'] == true,
      );
}

class ChatSession {
  final String id;
  final String title;
  final bool pinned;
  final int updatedAt;
  final List<ChatMessage> messages;

  const ChatSession({
    required this.id,
    required this.title,
    this.pinned = false,
    required this.updatedAt,
    required this.messages,
  });

  ChatSession copyWith({
    String? title,
    bool? pinned,
    int? updatedAt,
    List<ChatMessage>? messages,
  }) =>
      ChatSession(
        id: id,
        title: title ?? this.title,
        pinned: pinned ?? this.pinned,
        updatedAt: updatedAt ?? this.updatedAt,
        messages: messages ?? this.messages,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'pinned': pinned,
        'updatedAt': updatedAt,
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> j) => ChatSession(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? 'Cuộc trò chuyện mới').toString(),
        pinned: j['pinned'] == true,
        updatedAt: (j['updatedAt'] is int)
            ? j['updatedAt'] as int
            : DateTime.now().millisecondsSinceEpoch,
        messages: (j['messages'] is List)
            ? (j['messages'] as List)
                .whereType<Map<String, dynamic>>()
                .map(ChatMessage.fromJson)
                .toList()
            : const [],
      );
}

class NoteItem {
  final String id;
  final String title;
  final String content;
  final bool pinned;
  final int updatedAt;

  const NoteItem({
    required this.id,
    required this.title,
    required this.content,
    this.pinned = false,
    required this.updatedAt,
  });

  NoteItem copyWith({
    String? title,
    String? content,
    bool? pinned,
    int? updatedAt,
  }) =>
      NoteItem(
        id: id,
        title: title ?? this.title,
        content: content ?? this.content,
        pinned: pinned ?? this.pinned,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'pinned': pinned,
        'updatedAt': updatedAt,
      };

  factory NoteItem.fromJson(Map<String, dynamic> j) => NoteItem(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? 'Ghi chú mới').toString(),
        content: (j['content'] ?? '').toString(),
        pinned: j['pinned'] == true,
        updatedAt: (j['updatedAt'] is int)
            ? j['updatedAt'] as int
            : DateTime.now().millisecondsSinceEpoch,
      );
}

class MailLetter {
  final String id;
  final String title;
  final String body;
  final String footer;
  final String timeLabel;
  final String icon;
  final int colorStart;
  final int colorEnd;
  final bool isRead;

  const MailLetter({
    required this.id,
    required this.title,
    required this.body,
    required this.footer,
    required this.timeLabel,
    required this.icon,
    required this.colorStart,
    required this.colorEnd,
    this.isRead = false,
  });

  MailLetter copyWith({bool? isRead}) => MailLetter(
        id: id,
        title: title,
        body: body,
        footer: footer,
        timeLabel: timeLabel,
        icon: icon,
        colorStart: colorStart,
        colorEnd: colorEnd,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'footer': footer,
        'timeLabel': timeLabel,
        'icon': icon,
        'colorStart': colorStart,
        'colorEnd': colorEnd,
        'isRead': isRead,
      };

  factory MailLetter.fromJson(Map<String, dynamic> j) => MailLetter(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        footer: (j['footer'] ?? '').toString(),
        timeLabel: (j['timeLabel'] ?? '').toString(),
        icon: (j['icon'] ?? '💌').toString(),
        colorStart: (j['colorStart'] is int) ? j['colorStart'] as int : 0xFF284B8C,
        colorEnd: (j['colorEnd'] is int) ? j['colorEnd'] as int : 0xFF6B3FA0,
        isRead: j['isRead'] == true,
      );
}

class NotifItem {
  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final String category;
  final bool isRead;

  const NotifItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.category,
    this.isRead = false,
  });

  NotifItem copyWith({bool? isRead}) => NotifItem(
        id: id,
        title: title,
        body: body,
        timeLabel: timeLabel,
        category: category,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'timeLabel': timeLabel,
        'category': category,
        'isRead': isRead,
      };

  factory NotifItem.fromJson(Map<String, dynamic> j) => NotifItem(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        timeLabel: (j['timeLabel'] ?? '').toString(),
        category: (j['category'] ?? 'system').toString(),
        isRead: j['isRead'] == true,
      );
}

class ScheduledRoutine {
  final String id;
  final String name;
  final String repeat;
  final String timeStr;
  final bool enabled;

  const ScheduledRoutine({
    required this.id,
    required this.name,
    required this.repeat,
    required this.timeStr,
    this.enabled = true,
  });

  ScheduledRoutine copyWith({bool? enabled, String? name, String? repeat, String? timeStr}) =>
      ScheduledRoutine(
        id: id,
        name: name ?? this.name,
        repeat: repeat ?? this.repeat,
        timeStr: timeStr ?? this.timeStr,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'repeat': repeat,
        'timeStr': timeStr,
        'enabled': enabled,
      };

  factory ScheduledRoutine.fromJson(Map<String, dynamic> j) => ScheduledRoutine(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        repeat: (j['repeat'] ?? 'Hàng ngày').toString(),
        timeStr: (j['timeStr'] ?? '07:00').toString(),
        enabled: j['enabled'] != false,
      );
}
