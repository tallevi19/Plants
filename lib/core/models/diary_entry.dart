import 'dart:convert';

class DiaryEntry {
  final String id;
  final String plantId;
  final String plantName;
  final String note;
  final DateTime date;
  final String? imagePath;
  final List<String> tags;

  const DiaryEntry({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.note,
    required this.date,
    this.imagePath,
    this.tags = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantId': plantId,
        'plantName': plantName,
        'note': note,
        'date': date.toIso8601String(),
        'imagePath': imagePath,
        'tags': tags,
      };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] as String,
      plantId: json['plantId'] as String? ?? '',
      plantName: json['plantName'] as String? ?? '',
      note: json['note'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      imagePath: json['imagePath'] as String?,
      tags: List<String>.from(json['tags'] as List? ?? []),
    );
  }

  DiaryEntry copyWith({
    String? id,
    String? plantId,
    String? plantName,
    String? note,
    DateTime? date,
    String? imagePath,
    List<String>? tags,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      plantId: plantId ?? this.plantId,
      plantName: plantName ?? this.plantName,
      note: note ?? this.note,
      date: date ?? this.date,
      imagePath: imagePath ?? this.imagePath,
      tags: tags ?? this.tags,
    );
  }

  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }

  String get formattedDate {
    final d = date;
    return '${d.day}/${d.month}/${d.year}';
  }

  String get formattedTime {
    final d = date;
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String encodeList(List<DiaryEntry> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<DiaryEntry> decodeList(String encoded) {
    final decoded = jsonDecode(encoded) as List;
    return decoded.map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>)).toList();
  }
}

class ProgressMilestone {
  final String id;
  final String plantId;
  final String plantName;
  final String title;
  final String note;
  final DateTime date;
  final String? imagePath;
  final String type; // 'leaf', 'flower', 'repot', 'prune', 'fertilize', 'custom'

  const ProgressMilestone({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.title,
    required this.note,
    required this.date,
    this.imagePath,
    this.type = 'custom',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantId': plantId,
        'plantName': plantName,
        'title': title,
        'note': note,
        'date': date.toIso8601String(),
        'imagePath': imagePath,
        'type': type,
      };

  factory ProgressMilestone.fromJson(Map<String, dynamic> json) {
    return ProgressMilestone(
      id: json['id'] as String,
      plantId: json['plantId'] as String? ?? '',
      plantName: json['plantName'] as String? ?? '',
      title: json['title'] as String? ?? '',
      note: json['note'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      imagePath: json['imagePath'] as String?,
      type: json['type'] as String? ?? 'custom',
    );
  }

  String get formattedDate {
    final d = date;
    return '${d.day}/${d.month}/${d.year}';
  }

  static String encodeList(List<ProgressMilestone> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<ProgressMilestone> decodeList(String encoded) {
    final decoded = jsonDecode(encoded) as List;
    return decoded
        .map((e) => ProgressMilestone.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

class ChatMessage {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      content: json['content'] as String,
      isUser: json['isUser'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  static String encodeList(List<ChatMessage> list) =>
      jsonEncode(list.map((e) => e.toJson()).toList());

  static List<ChatMessage> decodeList(String encoded) {
    final decoded = jsonDecode(encoded) as List;
    return decoded.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
  }
}
