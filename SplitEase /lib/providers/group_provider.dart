import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/group.dart';
import '../services/firestore_service.dart';

class GroupProvider extends ChangeNotifier {
  final FirestoreService _fs;
  StreamSubscription<List<Group>>? _sub;
  List<Group> _groups = [];
  String? _uid;

  GroupProvider(this._fs);
  List<Group> get groups => _groups;

  void bindUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _sub?.cancel();
    if (uid == null) {
      _groups = [];
      notifyListeners();
      return;
    }
    _sub = _fs.userGroupsStream(uid).listen((g) {
      _groups = g;
      notifyListeners();
    });
  }

  Future<String> createGroup({
    required String name,
    required AppUser creator,
    required List<AppUser> members,
    String currency = 'BDT',
  }) {
    final ids = {creator.uid, ...members.map((m) => m.uid)}.toList();
    final names = <String, String>{
      creator.uid: creator.name,
      for (final m in members) m.uid: m.name,
    };
    return _fs.createGroup(
      name: name.trim(),
      createdBy: creator.uid,
      memberIds: ids,
      memberNames: names,
      currency: currency,
    );
  }

  Future<void> addMember(String gid, AppUser u) =>
      _fs.addMember(gid, u.uid, u.name);

  Future<void> removeMember(String gid, String uid) =>
      _fs.removeMember(gid, uid);

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
