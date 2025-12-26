import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';
import '../utils/privacy_helper.dart';

class SyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<MessageModel>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        var data = doc.data();
        return MessageModel(
          senderId: data['senderId'],
          senderAlias: data['senderAlias'],
          text: PrivacyHelper.decrypt(data['text']),
          timestamp: data['timestamp'],
          status: data['status'],
        );
      }).toList();
    });
  }

  Future<void> sendMessage(String chatId, MessageModel message) async {
    final encryptedText = PrivacyHelper.encrypt(message.text);
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add({
      'senderId': message.senderId,
      'senderAlias': message.senderAlias,
      'text': encryptedText,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'sent',
    });
  }

  Future<void> leaveChat(String chatId) async {
    // In a real app, you might want to only delete if both users left,
    // or just mark as inactive. For this task, we follow the "Session Wiper" rule.
    var messages = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .get();
    for (var doc in messages.docs) {
      await doc.reference.delete();
    }
    await _firestore.collection('chats').doc(chatId).delete();
  }
}
