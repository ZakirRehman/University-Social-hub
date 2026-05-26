import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final String? mediaUrl;
  final String messageType; // text, image, audio, file
  final Map<String, dynamic> reactions; // userId: emoji
  final DateTime? timestamp;

  MessageModel({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    this.mediaUrl,
    this.messageType = 'text',
    this.reactions = const {},
    this.timestamp,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map, String documentId) {
    return MessageModel(
      id: documentId,
      text: map['text'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? 'Unknown',
      mediaUrl: map['mediaUrl'],
      messageType: map['messageType'] ?? 'text',
      reactions: Map<String, dynamic>.from(map['reactions'] ?? {}),
      timestamp: (map['timestamp'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'senderId': senderId,
      'senderName': senderName,
      'mediaUrl': mediaUrl,
      'messageType': messageType,
      'reactions': reactions,
      'timestamp': timestamp != null ? Timestamp.fromDate(timestamp!) : FieldValue.serverTimestamp(),
    };
  }
}
