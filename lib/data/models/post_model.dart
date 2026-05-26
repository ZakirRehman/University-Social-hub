import 'package:cloud_firestore/cloud_firestore.dart';

enum PostType { social, academic, meme, reel, announcement }

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorProfileUrl;
  final String content;
  final List<String> mediaUrls;
  final PostType type;
  final List<String> likes;
  final int commentsCount;
  final int repostsCount;
  final List<String> tags;
  final DateTime createdAt;
  final bool isVerified;
  final String? societyId; // If posted by a society
  final String? startupId; // If posted by a startup

  PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorProfileUrl,
    required this.content,
    required this.mediaUrls,
    required this.type,
    required this.likes,
    required this.commentsCount,
    required this.repostsCount,
    required this.tags,
    required this.createdAt,
    this.isVerified = false,
    this.societyId,
    this.startupId,
  });

  factory PostModel.fromMap(Map<String, dynamic> map, String documentId) {
    return PostModel(
      id: documentId,
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? 'Unknown',
      authorProfileUrl: map['authorProfileUrl'] ?? '',
      content: map['content'] ?? '',
      mediaUrls: List<String>.from(map['mediaUrls'] ?? []),
      type: PostType.values.firstWhere(
        (e) => e.name == (map['type'] ?? 'social'),
        orElse: () => PostType.social,
      ),
      likes: List<String>.from(map['likes'] ?? []),
      commentsCount: map['commentsCount'] ?? 0,
      repostsCount: map['repostsCount'] ?? 0,
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isVerified: map['isVerified'] ?? false,
      societyId: map['societyId'],
      startupId: map['startupId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorProfileUrl': authorProfileUrl,
      'content': content,
      'mediaUrls': mediaUrls,
      'type': type.name,
      'likes': likes,
      'commentsCount': commentsCount,
      'repostsCount': repostsCount,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'isVerified': isVerified,
      'societyId': societyId,
      'startupId': startupId,
    };
  }

  PostModel copyWith({
    String? content,
    List<String>? mediaUrls,
    List<String>? likes,
    int? commentsCount,
    int? repostsCount,
  }) {
    return PostModel(
      id: id,
      authorId: authorId,
      authorName: authorName,
      authorProfileUrl: authorProfileUrl,
      content: content ?? this.content,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      type: type,
      likes: likes ?? this.likes,
      commentsCount: commentsCount ?? this.commentsCount,
      repostsCount: repostsCount ?? this.repostsCount,
      tags: tags,
      createdAt: createdAt,
      isVerified: isVerified,
      societyId: societyId,
      startupId: startupId,
    );
  }
}
