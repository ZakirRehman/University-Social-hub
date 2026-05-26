import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String role;
  final String department;
  final String profileImageUrl;
  final String bio;
  final String githubUrl;
  final String linkedinUrl;
  final List<String> badges;
  final List<String> followers;
  final List<String> following;
  final int activityScore;
  final bool isVerified;
  final String semester;
  final String rollNumber;
  final String section;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    required this.department,
    required this.profileImageUrl,
    this.bio = '',
    this.githubUrl = '',
    this.linkedinUrl = '',
    this.badges = const [],
    this.followers = const [],
    this.following = const [],
    this.activityScore = 0,
    this.isVerified = false,
    this.semester = '',
    this.rollNumber = '',
    this.section = '',
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: map['uid'] ?? documentId,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? 'student',
      department: map['department'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
      bio: map['bio'] ?? '',
      githubUrl: map['githubUrl'] ?? '',
      linkedinUrl: map['linkedinUrl'] ?? '',
      badges: List<String>.from(map['badges'] ?? []),
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      activityScore: map['activityScore'] ?? 0,
      isVerified: map['isVerified'] ?? false,
      semester: map['semester'] ?? '',
      rollNumber: map['rollNumber'] ?? '',
      section: map['section'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role,
      'department': department,
      'profileImageUrl': profileImageUrl,
      'bio': bio,
      'githubUrl': githubUrl,
      'linkedinUrl': linkedinUrl,
      'badges': badges,
      'followers': followers,
      'following': following,
      'activityScore': activityScore,
      'isVerified': isVerified,
      'semester': semester,
      'rollNumber': rollNumber,
      'section': section,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}
