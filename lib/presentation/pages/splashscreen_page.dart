import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({super.key});

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  void _checkAuthState() async {
    // Give a small delay for the splash screen to be visible
    await Future.delayed(const Duration(seconds: 2));

    // Listen to authentication state changes
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (mounted) {
        // Ensure the widget is still in the tree before navigating
        if (user == null) {
          // User is not signed in, navigate to Login Page
          Navigator.of(context).pushReplacementNamed('/login');
        } else {
          // User is signed in, navigate to Home Page
          Navigator.of(context).pushReplacementNamed('/home');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f2ef),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // You can add your app logo or a loading animation here
            Image.asset(
              'assets/images/logo.jpeg', // Replace with your logo path
              width: 200,
              height: 250,
            ),
            const SizedBox(height: 20),
            const Text(
              'TBC Screening App',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
