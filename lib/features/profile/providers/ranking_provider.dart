import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/student_model.dart';
import '../../../data/models/user_model.dart';

// Provides a list of top students by points
final topStudentsProvider = StreamProvider<List<StudentModel>>((ref) {
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('students')
      .orderBy('stats.points', descending: true)
      .limit(50)
      .snapshots()
      .asyncMap((snapshot) async {
    List<StudentModel> students = [];
    
    for (var doc in snapshot.docs) {
      final student = StudentModel.fromMap(doc.data(), doc.id);
      
      // Fetch the corresponding user document to get name/avatar
      final userDoc = await firestore.collection('users').doc(student.uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        student.user = UserModel.fromMap(userDoc.data()!, userDoc.id);
      }
      
      students.add(student);
    }
    
    return students;
  });
});
