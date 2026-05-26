import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/post_model.dart';

final postsProvider = StreamProvider<List<PostModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('posts')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => PostModel.fromMap(doc.data(), doc.id))
        .toList();
  });
});

final trendingPostsProvider = StreamProvider<List<PostModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('posts')
      .orderBy('likesCount', descending: true)
      .limit(10)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => PostModel.fromMap(doc.data(), doc.id))
        .toList();
  });
});

class PostRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> toggleLike(String postId, String userId) async {
    final docRef = _firestore.collection('posts').doc(postId);
    final doc = await docRef.get();
    
    if (doc.exists) {
      final likes = List<String>.from(doc.data()?['likes'] ?? []);
      if (likes.contains(userId)) {
        await docRef.update({
          'likes': FieldValue.arrayRemove([userId]),
          'likesCount': FieldValue.increment(-1),
        });
      } else {
        await docRef.update({
          'likes': FieldValue.arrayUnion([userId]),
          'likesCount': FieldValue.increment(1),
        });
      }
    }
  }

  Future<void> addComment(String postId, String authorId, String authorName, String content) async {
    await _firestore.collection('posts').doc(postId).collection('comments').add({
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'createdAt': FieldValue.serverTimestamp(),
      'likes': [],
    });

    await _firestore.collection('posts').doc(postId).update({
      'commentsCount': FieldValue.increment(1),
    });
  }

  Future<void> deletePost(String postId) async {
    await _firestore.collection('posts').doc(postId).delete();
  }
}

final postRepositoryProvider = Provider((ref) => PostRepository());
