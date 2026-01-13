import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// USAGE:
// 1. Run this file in your main.dart or a temporary runner.
// 2. Call createAdmin("admin@healthcare.com", "password123", "Super Admin");

Future<void> createAdmin(String email, String password, String name) async {
  try {
    debugPrint("Creating Admin User...");

    // 1. Create Auth User
    UserCredential cred;
    try {
      cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      if (e.toString().contains("email-already-in-use")) {
        debugPrint("User already exists. Attempting to promote to Admin...");
        // If user exists, we can't get the UID easily without signing in.
        // For simplicity in this script, we assume a sign-in or just manual DB update.
        // Let's try to sign in to get the UID.
        cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        rethrow;
      }
    }

    final String uid = cred.user!.uid;
    debugPrint("User UID: $uid");

    // 2. Create/Update Firestore User Doc with 'admin' role
    final userMap = {
      'uid': uid,
      'email': email,
      'name': name,
      'role': 'admin', // KEY: This grants access
      'isVerified': true,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set(userMap, SetOptions(merge: true));

    debugPrint("SUCCESS: User $email is now an Admin.");
    debugPrint("UID: $uid");
  } catch (e) {
    debugPrint("ERROR creating admin: $e");
  }
}
