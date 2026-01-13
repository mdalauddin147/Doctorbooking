import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';
import '../admin/web/admin_layout.dart';
import '../doctor/doctor_home_screen.dart';
import '../patient/patient_dashboard.dart';
import '../patient/patient_profile_setup_screen.dart';
import '../doctor/doctor_profile_setup_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // 1. Show loading while checking auth state
    if (authProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // 2. Handle Not Logged In
    if (authProvider.user == null) {
      return const LoginScreen();
    }

    final userModel = authProvider.userModel;

    // 3. Handle Authenticated but no Firestore profile
    if (userModel == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.orange),
              const SizedBox(height: 16),
              const Text(
                "Profile Not Found",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Your account exists but has no profile data.\nPlease contact support.",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => authProvider.signOut(),
                child: const Text("Logout"),
              ),
            ],
          ),
        ),
      );
    }

    // 4. Role-based Routing with Profile Completion Check
    if (authProvider.isPatient) {
      if (!authProvider.isProfileComplete) {
        return PatientProfileSetupScreen(
          uid: userModel.uid,
          email: userModel.email,
          name: userModel.name,
        );
      }
      return const PatientDashboard();
    } else if (authProvider.isDoctor) {
      if (!authProvider.isProfileComplete) {
        return DoctorProfileSetupScreen(
          uid: userModel.uid,
          email: userModel.email,
          name: userModel.name,
        );
      }
      return const DoctorHomeScreen();
    } else if (authProvider.isAdmin) {
      return const AdminLayout();
    }

    // Fallback
    return const LoginScreen();
  }
}
