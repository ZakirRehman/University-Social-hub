import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Sign in with email and password
  Future<UserCredential> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      
      if (credential.user != null && !credential.user!.emailVerified) {
        // Allow them to log in, but the router will redirect them to /verify-email
      }
      
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // Register with email and password
  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String role,
    required String department,
    required String semester,
    required String rollNumber,
    required String section,
    XFile? profileImage,
  }) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );

      // Create user document in Firestore
      if (credential.user != null) {
        // Send verification email
        await credential.user!.sendEmailVerification();

        String profileImageUrl = '';
        if (profileImage != null) {
          try {
            final ref = _storage.ref().child('profile_pictures').child('${credential.user!.uid}.jpg');
            final bytes = await profileImage.readAsBytes();
            await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
            profileImageUrl = await ref.getDownloadURL();
          } catch (e) {
            debugPrint('Error uploading profile image: $e');
            // Continue registration even if image upload fails, 
            // we'll just have an empty profile image URL.
          }
        }

        // Initialize all fields from UserModel to ensure data consistency
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'uid': credential.user!.uid,
          'email': email,
          'name': name,
          'role': role,
          'department': department,
          'semester': semester,
          'rollNumber': rollNumber,
          'section': section,
          'profileImageUrl': profileImageUrl,
          'bio': '',
          'githubUrl': '',
          'linkedinUrl': '',
          'badges': [],
          'followers': [],
          'following': [],
          'activityScore': 0,
          'isVerified': false,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // If student, create student profile document
        if (role == 'student') {
          await _firestore.collection('students').doc(credential.user!.uid).set({
            'uid': credential.user!.uid,
            'semester': semester,
            'rollNumber': rollNumber,
            'section': section,
            'skills': [],
            'socialLinks': {},
            'followers': [],
            'following': [],
            'stats': {
              'points': 0,
              'projectsCompleted': 0,
            }
          });
        }
      }
      
      // The router will automatically redirect them to /verify-email
      // since they are now logged in but not verified.
      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Reload user
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }
}
