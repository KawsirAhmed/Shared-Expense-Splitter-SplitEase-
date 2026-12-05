import 'package:cloud_firestore/cloud_firestore.dart';

class Settlement {
  final String id;
  final String fromUser;
  final String toUser;
  final int amount;
  final DateTime createdAt;

  const Settlement({
    required this.id,
    required this.fromUser,
    required this.toUser,
    required this.amount,
    required this.createdAt,
  });

  factory Settlement.fromMap(String id, Map<String, dynamic> m) => Settlement(
        id: id,
        fromUser: m['fromUser'] ?? '',
        toUser: m['toUser'] ?? '',
        amount: (m['amount'] as num).toInt(),
        createdAt: _ts(m['createdAt']),
      );

  static DateTime _ts(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    return DateTime.now();
  }
}
