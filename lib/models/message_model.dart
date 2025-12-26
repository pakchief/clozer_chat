import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String senderId;
  final String senderAlias;
  final String text;
  final Timestamp timestamp;
  final String status; // 'sent', 'pending'

  MessageModel({
    required this.senderId,
    required this.senderAlias,
    required this.text,
    required this.timestamp,
    this.status = 'sent',
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderAlias': senderAlias,
      'text': text,
      'timestamp': timestamp,
      'status': status,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      senderId: map['senderId'] ?? '',
      senderAlias: map['senderAlias'] ?? '',
      text: map['text'] ?? '',
      timestamp: map['timestamp'] ?? Timestamp.now(),
      status: map['status'] ?? 'sent',
    );
  }
}
