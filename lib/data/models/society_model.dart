import 'package:cloud_firestore/cloud_firestore.dart';

class SocietyModel {
  final String id;
  final String name;
  final String description;
  final String logoUrl;
  final String bannerUrl;
  final String category; // e.g., Tech, Sports, Arts
  final List<String> members;
  final List<String> admins;
  final bool isRecruiting;
  final String? recruitmentFormUrl;
  final Map<String, dynamic> socialLinks;
  final DateTime createdAt;

  SocietyModel({
    required this.id,
    required this.name,
    required this.description,
    required this.logoUrl,
    required this.bannerUrl,
    required this.category,
    required this.members,
    required this.admins,
    required this.isRecruiting,
    this.recruitmentFormUrl,
    required this.socialLinks,
    required this.createdAt,
  });

  factory SocietyModel.fromMap(Map<String, dynamic> map, String documentId) {
    return SocietyModel(
      id: documentId,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      logoUrl: map['logoUrl'] ?? '',
      bannerUrl: map['bannerUrl'] ?? '',
      category: map['category'] ?? 'General',
      members: List<String>.from(map['members'] ?? []),
      admins: List<String>.from(map['admins'] ?? []),
      isRecruiting: map['isRecruiting'] ?? false,
      recruitmentFormUrl: map['recruitmentFormUrl'],
      socialLinks: Map<String, dynamic>.from(map['socialLinks'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'logoUrl': logoUrl,
      'bannerUrl': bannerUrl,
      'category': category,
      'members': members,
      'admins': admins,
      'isRecruiting': isRecruiting,
      'recruitmentFormUrl': recruitmentFormUrl,
      'socialLinks': socialLinks,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
