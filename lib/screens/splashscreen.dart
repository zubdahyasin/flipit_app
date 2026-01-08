import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'welcomescreen.dart'; 
import 'dashboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller for a smooth appearance
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500), // Time it takes to fully appear
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);

    // Start the animation immediately
    _controller.forward();

    // Timer handles the 4-second delay as requested
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        _checkUserStatus();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _checkUserStatus() {
    // Check for existing Firebase session
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // Existing user: direct to Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } else {
      // New user/No session: direct to Welcome Screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logo.jpg',
                width: 250,
                height: 250,
                fit: BoxFit.contain,
              ),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontFamily: 'Sigmar',
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: 'Flip',
                      style: TextStyle(color: Color(0xFF03A9F4)),
                    ),
                    TextSpan(
                      text: 'It',
                      style: TextStyle(color: Color(0xFF1A0B6B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}