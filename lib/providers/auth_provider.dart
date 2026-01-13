import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../models/patient_model.dart';
import '../models/doctor_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? _user;
  UserModel? _userModel;
  bool _isLoading = true;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;

  // Role getters for convenience
  bool get isPatient => _userModel?.role == UserRole.patient;
  bool get isDoctor => _userModel?.role == UserRole.doctor;
  bool get isAdmin => _userModel?.role == UserRole.admin;

  // Check if profile details are fully loaded for the role
  bool get isProfileComplete {
    if (_userModel == null) return false;
    if (isPatient) return _userModel is PatientModel;
    if (isDoctor) return _userModel is DoctorModel;
    if (isAdmin) return true; // Admin doesn't have a specialized profile yet
    return false;
  }

  AuthProvider() {
    _init();
  }

  void _init() {
    _auth.authStateChanges().listen((User? user) async {
      debugPrint("Auth State Change: User is ${user?.uid}");
      _isLoading = true;
      notifyListeners();

      _user = user;
      if (user != null) {
        await _fetchUserModel(user.uid);
      } else {
        _userModel = null;
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> _fetchUserModel(String uid) async {
    try {
      debugPrint("Fetching user model for UID: $uid");
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        debugPrint("User data found: $data");
        final roleStr = (data['role'] ?? 'patient')
            .toString()
            .toLowerCase()
            .trim();

        try {
          if (roleStr == 'patient') {
            _userModel = PatientModel.fromMap(data);
          } else if (roleStr == 'doctor') {
            _userModel = DoctorModel.fromMap(data);
          } else if (roleStr == 'admin') {
            _userModel = UserModel.fromMap(data);
          } else {
            _userModel = UserModel.fromMap(data);
          }
        } catch (parseError) {
          debugPrint(
            "Error parsing specialized model: $parseError. Falling back to base UserModel.",
          );
          _userModel = UserModel.fromMap(data);
        }
        debugPrint("User Model assigned as: ${_userModel?.role}");
      } else {
        debugPrint(
          "No document found in Firestore 'users' collection for UID: $uid",
        );
        _userModel = null;
      }
    } catch (e) {
      debugPrint("Error fetching user model: $e");
      _userModel = null;
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      debugPrint("Attempting sign in with email: $email");
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      debugPrint("Sign in failed: $e");
      rethrow;
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      _isLoading = true;
      notifyListeners();

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      return userCredential;
    } catch (e) {
      debugPrint("Google Sign-In failed: $e");
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    notifyListeners();
  }
}
