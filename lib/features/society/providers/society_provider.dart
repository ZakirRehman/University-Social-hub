import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/society_model.dart';

final societiesProvider = StreamProvider<List<SocietyModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('societies')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) {
        final firestoreSocieties = snap.docs
            .map((doc) => SocietyModel.fromMap(doc.data(), doc.id))
            .toList();
        
        // Add requested societies statically if they don't exist in Firestore
        final staticSocieties = [
          SocietyModel(
            id: 'aust_asr',
            name: 'AUST ASR',
            description: 'AUST Social Responsibility Society focuses on creating positive social impact through orphanage visits and community empowerment events.',
            category: 'Social',
            bannerUrl: 'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?q=80&w=800',
            logoUrl: '',
            members: [],
            admins: [],
            socialLinks: {},
            isRecruiting: true,
            createdAt: DateTime.now(),
          ),
          SocietyModel(
            id: 'career_counseling',
            name: 'Career Counseling Society',
            description: 'Guiding students towards professional excellence through workshops, industry mentorship, and strategic career planning.',
            category: 'Business',
            bannerUrl: 'https://images.unsplash.com/photo-1521791136064-7986c2959213?q=80&w=800',
            logoUrl: '',
            members: [],
            admins: [],
            socialLinks: {},
            isRecruiting: true,
            createdAt: DateTime.now(),

          ),
        ];

        return [...staticSocieties, ...firestoreSocieties];
      });
});

final recruitingSocietiesProvider = StreamProvider<List<SocietyModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('societies')
      .where('isRecruiting', isEqualTo: true)
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => SocietyModel.fromMap(doc.data(), doc.id))
          .toList());
});
