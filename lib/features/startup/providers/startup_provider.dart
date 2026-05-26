import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/startup_model.dart';

final startupsProvider = StreamProvider<List<StartupModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('startups')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => StartupModel.fromMap(doc.data(), doc.id))
          .toList());
});

final hiringStartupsProvider = StreamProvider<List<StartupModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('startups')
      .where('isHiring', isEqualTo: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => StartupModel.fromMap(doc.data(), doc.id))
          .toList());
});
