import 'dart:convert';

class ActionItem {
  const ActionItem({
    required this.id,
    required this.title,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String note;
  final DateTime createdAt;

  factory ActionItem.create({required String title, required String note}) {
    final now = DateTime.now().toIso8601String();
    return ActionItem(
      id: now,
      title: title,
      note: note,
      createdAt: DateTime.now(),
    );
  }

  factory ActionItem.fromJson(Map<String, dynamic> json) {
    return ActionItem(
      id: json['id'] as String,
      title: json['title'] as String,
      note: json['note'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
  };

  static String encodeList(List<ActionItem> items) {
    final data = items.map((e) => e.toJson()).toList();
    return jsonEncode(data);
  }

  static List<ActionItem> decodeList(String value) {
    final dynamic raw = jsonDecode(value);
    if (raw is! List) return [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(ActionItem.fromJson)
        .toList();
  }
}
