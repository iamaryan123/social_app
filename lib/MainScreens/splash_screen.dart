import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/MainScreens/dashboard_page.dart';
import 'package:social_app/MainScreens/login_page.dart';
import 'package:social_app/MainScreens/complete_profile.dart';

import 'auto_selection.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Add a delay to simulate splash screen duration
    Future.delayed(const Duration(seconds: 3), () {
      _checkAuthentication();
    });
  }

  // Method to check authentication and navigate accordingly
  void _checkAuthentication() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _checkUserProfile(user);
      } else {
        // Navigate to LoginPage if no user is found
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (context) => const LoginPage()),
        // );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) =>  AuthSelectionScreen()),
        );
      }
    });
  }

  // Method to check if user profile is set, navigate accordingly
  void _checkUserProfile(User user) {
    FirebaseFirestore.instance.collection('users').doc(user.uid).get().then((userSnapshot) {
      if (userSnapshot.exists) {
        var userData = userSnapshot.data()!;
        if (userData['firstName'] == null || userData['firstName'].isEmpty) {
          // Redirect to SetInfoPage if firstName is not set
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const SetInfoPage()),
          );
        } else {
          // Redirect to DashboardPage if user profile is complete
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardPage()),
          );
        }
      } else {
        // If no user data is found, navigate to SetInfoPage
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SetInfoPage()),
        );
      }
    }).catchError((e) {
      // Handle error and navigate to Dashboard if there’s an issue
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardPage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Image from assets
            Image.asset('assets/images/crm_splash_logo.png', width: 250, height: 250),
            const SizedBox(height: 100),
            // Loading indicator
            const CustomLoadingIndicator(),
          ],
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen(); // Show splash screen while checking auth state
        } else if (snapshot.hasData) {
          User? user = snapshot.data;
          if (user != null) {
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CustomLoadingIndicator(
                  ));
                } else if (userSnapshot.hasData) {
                  var userData = userSnapshot.data!;
                  if (userData['firstName'] == null || userData['firstName'].isEmpty) {
                    return const SetInfoPage(); // Go to profile setup if first name is missing
                  } else {
                    return const DashboardPage(); // Go to Dashboard if profile is complete
                  }
                } else {
                  return const DashboardPage(); // If error, go to Dashboard
                }
              },
            );
          } else {
            return const LoginPage(); // If no user, show login page
          }
        } else {
          return const LoginPage(); // If no user is logged in, show login page
        }
      },
    );
  }
}
