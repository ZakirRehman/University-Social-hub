import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  final String id;
  final String content;
  final String authorName;
  final String authorId;
  final String? parentId; // For nested comments
  final List<String> likes;
  final DateTime createdAt;

  CommentModel({
    required this.id,
    required this.content,
    required this.authorId,
    required this.authorName,
    this.parentId,
    required this.likes,
    required this.createdAt,
  });

  factory CommentModel.fromMap(Map<String, dynamic> map, String documentId) {
    return CommentModel(
      id: documentId,
      content: map['content'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? 'Unknown',
      parentId: map['parentId'],
      likes: List<String>.from(map['likes'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'authorId': authorId,
      'authorName': authorName,
      'parentId': parentId,
      'likes': likes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
