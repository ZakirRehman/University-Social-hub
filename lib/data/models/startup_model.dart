import 'package:cloud_firestore/cloud_firestore.dart';

class StartupModel {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final String logoUrl;
  final String bannerUrl;
  final List<String> founders; // User IDs
  final String stage; // e.g., Idea, MVP, Funded, Scaling
  final bool isHiring;
  final List<String> openPositions;
  final String websiteUrl;
  final Map<String, dynamic> socialLinks;
  final DateTime createdAt;
  final int fundingAmount; // In PKR or USD, optional

  StartupModel({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.logoUrl,
    required this.bannerUrl,
    required this.founders,
    required this.stage,
    required this.isHiring,
    required this.openPositions,
    required this.websiteUrl,
    required this.socialLinks,
    required this.createdAt,
    this.fundingAmount = 0,
  });

  factory StartupModel.fromMap(Map<String, dynamic> map, String documentId) {
    return StartupModel(
      id: documentId,
      name: map['name'] ?? '',
      tagline: map['tagline'] ?? '',
      description: map['description'] ?? '',
      logoUrl: map['logoUrl'] ?? '',
      bannerUrl: map['bannerUrl'] ?? '',
      founders: List<String>.from(map['founders'] ?? []),
      stage: map['stage'] ?? 'Idea',
      isHiring: map['isHiring'] ?? false,
      openPositions: List<String>.from(map['openPositions'] ?? []),
      websiteUrl: map['websiteUrl'] ?? '',
      socialLinks: Map<String, dynamic>.from(map['socialLinks'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fundingAmount: map['fundingAmount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'tagline': tagline,
      'description': description,
      'logoUrl': logoUrl,
      'bannerUrl': bannerUrl,
      'founders': founders,
      'stage': stage,
      'isHiring': isHiring,
      'openPositions': openPositions,
      'websiteUrl': websiteUrl,
      'socialLinks': socialLinks,
      'createdAt': Timestamp.fromDate(createdAt),
      'fundingAmount': fundingAmount,
    };
  }
}
