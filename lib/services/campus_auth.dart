import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CampusAuth {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<User?> signInAnonymously(String alias) async {
    try {
      UserCredential result = await _auth.signInAnonymously();
      User? user = result.user;
      if (user != null) {
        await _firestore.collection('students').doc(user.uid).set({
          'alias': alias,
          'uid': user.uid,
          'lastSeen': FieldValue.serverTimestamp(),
        });
      }
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  String? get currentUid => _auth.currentUser?.uid;

  Future<String> getAlias(String uid) async {
    var doc = await _firestore.collection('students').doc(uid).get();
    return doc.data()?['alias'] ?? 'Unknown';
  }
}
