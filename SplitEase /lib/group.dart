import 'package:cloud_firestore/cloud_firestore.dart';

class Group {
  final String id;
  final String name;
  final String createdBy;
  final List<String> memberIds;
  final Map<String, String> memberNames;
  final String currency;
  final DateTime createdAt;

  const Group({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.memberIds,
    required this.memberNames,
    required this.currency,
    required this.createdAt,
  });

  factory Group.fromMap(String id, Map<String, dynamic> m) => Group(
        id: id,
        name: m['name'] ?? '',
        createdBy: m['createdBy'] ?? '',
        memberIds: List<String>.from(m['memberIds'] ?? []),
        memberNames: Map<String, String>.from(m['memberNames'] ?? {}),
        currency: m['currency'] ?? 'BDT',
        createdAt: _ts(m['createdAt']),
      );

  String nameOf(String uid) => memberNames[uid] ?? 'Former member';

  static DateTime _ts(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return DateTime.now();
  }
}
