import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import '../../../models/user_model.dart' as app_models;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<UserCredential> signIn({required String email, required String password}) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential> signUp({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String gender,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
        'gender': gender,
        'createdAt': DateTime.now().toIso8601String(),
      });
      await sendEmailVerification();
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> reloadUserAndCheckEmailVerification() async {
    try {
      await _auth.currentUser?.reload();
      return _auth.currentUser?.emailVerified ?? false;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get current user from Firestore
  Future<app_models.User?> getCurrentUser() async {
    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser == null) {
        debugPrint('getCurrentUser: Firebase Auth user is null');
        return null;
      }

      // Get fresh auth token to ensure it's valid for Firestore
      try {
        await firebaseUser.getIdToken(true); // Force refresh to ensure token is valid
        debugPrint('getCurrentUser: Auth token refreshed successfully');
      } catch (tokenError) {
        debugPrint('getCurrentUser: Error getting auth token - $tokenError');
        // Continue anyway, the token might still be valid
      }

      debugPrint('getCurrentUser: Firebase Auth user exists: ${firebaseUser.uid}, email: ${firebaseUser.email}');
      
      try {
        final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
        
        // If document doesn't exist, create a basic one
        if (!doc.exists) {
          debugPrint('getCurrentUser: Document does not exist, creating basic user document...');
          final basicUserData = {
            'fullName': firebaseUser.displayName ?? firebaseUser.email?.split('@')[0] ?? 'User',
            'email': firebaseUser.email ?? '',
            'phoneNumber': firebaseUser.phoneNumber ?? '',
            'gender': '',
            'createdAt': DateTime.now().toIso8601String(),
          };
          
          try {
            await _firestore.collection('users').doc(firebaseUser.uid).set(basicUserData);
            debugPrint('getCurrentUser: Basic user document created successfully');
          } catch (writeError) {
            debugPrint('getCurrentUser: Error creating document - $writeError');
            rethrow; // Re-throw to be caught by outer catch
          }
          
          return app_models.User(
            id: firebaseUser.uid,
            fullName: basicUserData['fullName'] as String,
            email: basicUserData['email'] as String,
            phoneNumber: basicUserData['phoneNumber'] as String,
            gender: basicUserData['gender'] as String,
            profilePictureUrl: null,
            createdAt: DateTime.now(),
            updatedAt: null,
          );
        }

        debugPrint('getCurrentUser: Document exists, loading user data...');
        final data = doc.data();
        if (data == null) {
          debugPrint('getCurrentUser: Document exists but data is null');
          return null;
        }
        
        return app_models.User(
          id: firebaseUser.uid,
          fullName: data['fullName'] ?? '',
          email: data['email'] ?? firebaseUser.email ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          gender: data['gender'] ?? '',
          profilePictureUrl: data['profilePictureUrl'],
          createdAt: data['createdAt'] != null
              ? DateTime.parse(data['createdAt'])
              : DateTime.now(),
          updatedAt: data['updatedAt'] != null
              ? DateTime.parse(data['updatedAt'])
              : null,
        );
      } catch (firestoreError) {
        debugPrint('getCurrentUser: Firestore error - $firestoreError');
        rethrow; // Re-throw to be caught by outer catch
      }
    } catch (e, stackTrace) {
      debugPrint('getCurrentUser: Error occurred - $e');
      debugPrint('getCurrentUser: Stack trace: $stackTrace');
      // Re-throw the error so the caller can see what went wrong
      rethrow;
    }
  }

  // Update user information
  Future<void> updateUserInfo({
    required String uid,
    String? fullName,
    String? phoneNumber,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (fullName != null) {
        updateData['fullName'] = fullName;
      }
      if (phoneNumber != null) {
        updateData['phoneNumber'] = phoneNumber;
      }

      await _firestore.collection('users').doc(uid).update(updateData);
    } catch (e) {
      rethrow;
    }
  }

  // Upload profile picture
  Future<String> uploadProfilePicture(String uid, XFile imageFile) async {
    try {
      final ref = _storage.ref().child('profile_pictures/$uid.jpg');
      
      // Read bytes from XFile (works on both web and mobile)
      final bytes = await imageFile.readAsBytes();
      
      // Determine content type from file extension
      String contentType = 'image/jpeg';
      if (imageFile.path.toLowerCase().endsWith('.png')) {
        contentType = 'image/png';
      } else if (imageFile.path.toLowerCase().endsWith('.gif')) {
        contentType = 'image/gif';
      } else if (imageFile.path.toLowerCase().endsWith('.webp')) {
        contentType = 'image/webp';
      }
      
      // Upload with metadata (important for web CORS)
      final metadata = SettableMetadata(
        contentType: contentType,
        cacheControl: 'public, max-age=31536000',
      );
      
      await ref.putData(bytes, metadata);
      
      final url = await ref.getDownloadURL();
      
      await _firestore.collection('users').doc(uid).update({
        'profilePictureUrl': url,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      
      return url;
    } catch (e) {
      rethrow;
    }
  }
}
