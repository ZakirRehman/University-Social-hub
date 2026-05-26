import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/story_model.dart';

final storiesProvider = StreamProvider<List<StoryModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('stories')
      .where('expiresAt', isGreaterThan: Timestamp.now())
      .orderBy('expiresAt', descending: false)
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => StoryModel.fromMap(doc.data(), doc.id))
          .toList());
});
