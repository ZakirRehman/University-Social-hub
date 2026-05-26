import 'user_model.dart';

class StudentModel {
  final String uid;
  final String semester;
  final String rollNumber;
  final String section;
  final List<String> skills;
  final Map<String, dynamic> socialLinks;
  final List<String> followers;
  final List<String> following;
  final int points;
  final int projectsCompleted;

  // We can attach the base user model if we fetch it together, 
  // but for ranking, we might just need the student data + user name.
  // We'll fetch them separately or use a joined view.
  UserModel? user;

  StudentModel({
    required this.uid,
    required this.semester,
    required this.skills,
    required this.socialLinks,
    required this.followers,
    required this.following,
    required this.points,
    required this.projectsCompleted,
    this.rollNumber = '',
    this.section = '',
    this.user,
  });

  factory StudentModel.fromMap(Map<String, dynamic> map, String documentId) {
    final stats = map['stats'] as Map<String, dynamic>? ?? {};
    return StudentModel(
      uid: map['uid'] ?? documentId,
      semester: map['semester'] ?? '1',
      rollNumber: map['rollNumber'] ?? '',
      section: map['section'] ?? '',
      skills: List<String>.from(map['skills'] ?? []),
      socialLinks: Map<String, dynamic>.from(map['socialLinks'] ?? {}),
      followers: List<String>.from(map['followers'] ?? []),
      following: List<String>.from(map['following'] ?? []),
      points: stats['points'] ?? 0,
      projectsCompleted: stats['projectsCompleted'] ?? 0,
    );
  }
}
