import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_provider.dart';

final profileControllerProvider = Provider((ref) => ProfileController(ref));

class ProfileController {
  final Ref _ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  ProfileController(this._ref);

  Future<void> updateProfile({
    required String name,
    required String department,
    String? bio,
  }) async {
    final user = _ref.read(userProfileProvider).value;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'name': name,
        'department': department,
        'bio': bio,
      });
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }
}
