import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:text_hip/models/app_user.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> createIfNotExists(AppUser user) async {
    final doc = await _users.doc(user.id).get();
    if (!doc.exists) {
      await _users.doc(user.id).set(user.toMap(), SetOptions(merge: false));
    }
  }

  Future<void> upsert(AppUser user) async {
    await _users.doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> updateNickname(String userId, String nickname) async {
    await _users.doc(userId).update({
      'nickname': nickname,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<AppUser?> watchUser(String userId) {
    return _users.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromDoc(doc as DocumentSnapshot<Map<String, dynamic>>);
    });
  }

  Future<AppUser?> fetchUser(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) return null;
    return AppUser.fromDoc(doc as DocumentSnapshot<Map<String, dynamic>>);
  }
}


