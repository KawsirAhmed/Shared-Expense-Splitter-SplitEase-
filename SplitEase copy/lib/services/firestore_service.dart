import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/expense.dart';
import '../models/group.dart';
import '../models/settlement.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------- USERS ----------
  Future<void> createUserProfile(String uid, String name, String email) =>
      _db.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<AppUser?> getUser(String uid) async {
    final d = await _db.collection('users').doc(uid).get();
    return d.exists ? AppUser.fromMap(d.id, d.data()!) : null;
  }

  Future<AppUser?> findByEmail(String email) async {
    final q = await _db
        .collection('users')
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get();
    if (q.docs.isEmpty) return null;
    return AppUser.fromMap(q.docs.first.id, q.docs.first.data());
  }

  // ---------- GROUPS ----------
  Stream<List<Group>> userGroupsStream(String uid) => _db
      .collection('groups')
      .where('memberIds', arrayContains: uid)
      .snapshots()
      .map((s) => s.docs.map((d) => Group.fromMap(d.id, d.data())).toList());

  Stream<Group?> groupStream(String gid) => _db
      .collection('groups')
      .doc(gid)
      .snapshots()
      .map((d) => d.exists ? Group.fromMap(d.id, d.data()!) : null);

  Future<String> createGroup({
    required String name,
    required String createdBy,
    required List<String> memberIds,
    required Map<String, String> memberNames,
    String currency = 'BDT',
  }) async {
    final ref = await _db.collection('groups').add({
      'name': name,
      'createdBy': createdBy,
      'memberIds': memberIds,
      'memberNames': memberNames,
      'currency': currency,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> addMember(String gid, String uid, String name) async {
    await _db.collection('groups').doc(gid).update({
      'memberIds': FieldValue.arrayUnion([uid]),
      'memberNames.$uid': name,
    });
  }

  Future<void> removeMember(String gid, String uid) async {
    await _db.collection('groups').doc(gid).update({
      'memberIds': FieldValue.arrayRemove([uid]),
      'memberNames.$uid': FieldValue.delete(),
    });
  }

  // ---------- EXPENSES ----------
  Stream<List<Expense>> expensesStream(String gid) => _db
      .collection('groups')
      .doc(gid)
      .collection('expenses')
      .orderBy('date', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Expense.fromMap(d.id, d.data())).toList());

  Future<void> addExpense(String gid, Expense e) async {
    await _db.collection('groups').doc(gid).collection('expenses').add({
      ...e.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateExpense(String gid, Expense e) async {
    await _db
        .collection('groups')
        .doc(gid)
        .collection('expenses')
        .doc(e.id)
        .update(e.toMap());
  }

  Future<void> deleteExpense(String gid, String eid) async {
    await _db
        .collection('groups')
        .doc(gid)
        .collection('expenses')
        .doc(eid)
        .delete();
  }

  // ---------- SETTLEMENTS ----------
  Stream<List<Settlement>> settlementsStream(String gid) => _db
      .collection('groups')
      .doc(gid)
      .collection('settlements')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) =>
          s.docs.map((d) => Settlement.fromMap(d.id, d.data())).toList());

  Future<void> addSettlement(String gid, Settlement s) async {
    await _db.collection('groups').doc(gid).collection('settlements').add({
      'fromUser': s.fromUser,
      'toUser': s.toUser,
      'amount': s.amount,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}