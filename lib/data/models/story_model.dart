import 'package:cloud_firestore/cloud_firestore.dart';

class StoryModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorAvatarUrl;
  final String mediaUrl;
  final String type; // 'image', 'text', 'video'
  final String content; // text content if type is text
  final List<String> viewers;
  final DateTime expiresAt;
  final DateTime createdAt;

  StoryModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.mediaUrl,
    required this.type,
    required this.content,
    required this.viewers,
    required this.expiresAt,
    required this.createdAt,
  });

  factory StoryModel.fromMap(Map<String, dynamic> map, String documentId) {
    return StoryModel(
      id: documentId,
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorAvatarUrl: map['authorAvatarUrl'] ?? '',
      mediaUrl: map['mediaUrl'] ?? '',
      type: map['type'] ?? 'image',
      content: map['content'] ?? '',
      viewers: List<String>.from(map['viewers'] ?? []),
      expiresAt: (map['expiresAt'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(hours: 24)),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'mediaUrl': mediaUrl,
      'type': type,
      'content': content,
      'viewers': viewers,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
