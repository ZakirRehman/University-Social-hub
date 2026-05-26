import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../data/models/user_model.dart';

final userProfileProvider = StreamProvider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  final user = authState.value;

  if (user == null) {
    return Stream.value(null);
  }

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((snapshot) {
    if (snapshot.exists && snapshot.data() != null) {
      return UserModel.fromMap(snapshot.data()!, snapshot.id);
    }
    return null;
  });
});

final profileExistsProvider = FutureProvider<bool>((ref) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.value;
  if (user == null) return false;

  final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
  return doc.exists;
});

class UserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> toggleFollow(String currentUserId, String targetUserId) async {
    final currentUserRef = _firestore.collection('users').doc(currentUserId);
    final targetUserRef = _firestore.collection('users').doc(targetUserId);

    final currentUserDoc = await currentUserRef.get();
    if (currentUserDoc.exists) {
      final following = List<String>.from(currentUserDoc.data()?['following'] ?? []);
      if (following.contains(targetUserId)) {
        await currentUserRef.update({
          'following': FieldValue.arrayRemove([targetUserId]),
        });
        await targetUserRef.update({
          'followers': FieldValue.arrayRemove([currentUserId]),
        });
      } else {
        await currentUserRef.update({
          'following': FieldValue.arrayUnion([targetUserId]),
        });
        await targetUserRef.update({
          'followers': FieldValue.arrayUnion([currentUserId]),
        });
      }
    }
  }
}

final userRepositoryProvider = Provider((ref) => UserRepository());
