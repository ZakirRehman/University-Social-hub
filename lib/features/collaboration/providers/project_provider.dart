import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/project_model.dart';

import '../../profile/providers/user_provider.dart';

final projectsProvider = StreamProvider<List<ProjectModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('projects')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return ProjectModel.fromMap(doc.data(), doc.id);
    }).toList();
  });
});

final userProjectsProvider = StreamProvider<List<ProjectModel>>((ref) {
  final user = ref.watch(userProfileProvider).value;
  if (user == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('projects')
      .where('members', arrayContains: user.uid)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs.map((doc) {
      return ProjectModel.fromMap(doc.data(), doc.id);
    }).toList();
  });
});
