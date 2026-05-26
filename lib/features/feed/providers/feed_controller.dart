import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../profile/providers/user_provider.dart';

final feedControllerProvider = Provider((ref) => FeedController(ref));

class FeedController {
  final Ref _ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FeedController(this._ref);

  Future<void> likePost(String postId, List<String> currentLikes) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final uid = user.uid;
    final isLiked = currentLikes.contains(uid);

    try {
      if (isLiked) {
        await _firestore.collection('announcements').doc(postId).update({
          'likes': FieldValue.arrayRemove([uid]),
        });
      } else {
        await _firestore.collection('announcements').doc(postId).update({
          'likes': FieldValue.arrayUnion([uid]),
        });
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> addComment(String postId, String content) async {
    final userProfile = _ref.read(userProfileProvider).value;
    if (userProfile == null) return;

    try {
      final commentRef = _firestore.collection('announcements').doc(postId).collection('comments').doc();
      
      await _firestore.runTransaction((transaction) async {
        transaction.set(commentRef, {
          'content': content,
          'authorId': userProfile.uid,
          'authorName': userProfile.name,
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        transaction.update(_firestore.collection('announcements').doc(postId), {
          'commentCount': FieldValue.increment(1),
        });
      });
    } catch (e) {
      // Handle error
    }
  }
}
