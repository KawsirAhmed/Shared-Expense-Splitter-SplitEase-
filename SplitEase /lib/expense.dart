import 'package:cloud_firestore/cloud_firestore.dart';

class Expense {
  final String id;
  final String title;
  final String category;
  final int amount; // cents
  final String paidBy;
  final String splitType; // equal | exact | percent
  final Map<String, int> shares;
  final String createdBy;
  final DateTime date;
  final DateTime createdAt;

  const Expense({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.paidBy,
    required this.splitType,
    required this.shares,
    required this.createdBy,
    required this.date,
    required this.createdAt,
  });

  factory Expense.fromMap(String id, Map<String, dynamic> m) => Expense(
        id: id,
        title: m['title'] ?? '',
        category: m['category'] ?? 'General',
        amount: (m['amount'] as num).toInt(),
        paidBy: m['paidBy'] ?? '',
        splitType: m['splitType'] ?? 'equal',
        shares: (m['shares'] as Map).map(
          (k, v) => MapEntry(k as String, (v as num).toInt()),
        ),
        createdBy: m['createdBy'] ?? '',
        date: _ts(m['date']),
        createdAt: _ts(m['createdAt']),
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'category': category,
        'amount': amount,
        'paidBy': paidBy,
        'splitType': splitType,
        'shares': shares,
        'createdBy': createdBy,
        'date': Timestamp.fromDate(date),
      };

  static DateTime _ts(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return DateTime.now();
  }
}