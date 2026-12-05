import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> m) => AppUser(
        uid: id,
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        createdAt: _ts(m['createdAt']),
      );

  static DateTime _ts(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return DateTime.now();
  }
}
