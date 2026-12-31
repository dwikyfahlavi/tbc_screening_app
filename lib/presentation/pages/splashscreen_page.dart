import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tbc_screening_app/data/datasources/firebase_service.dart';

class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({super.key});

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage> {
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkAuthState() async {
    // Give a small delay for the splash screen to be visible
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    // Listen to authentication state changes once and cancel after routing
    _authSubscription = context
        .read<FirebaseService>()
        .auth
        .authStateChanges()
        .listen((User? user) {
      if (!mounted) return;
      _authSubscription?.cancel();
      _authSubscription = null;
      if (user == null) {
        Navigator.of(context).pushReplacementNamed('/login');
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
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
