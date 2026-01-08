import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers to capture the text typed by the user
  final TextEditingController _identifierController = TextEditingController(); // Can be name OR email
  final TextEditingController _passwordController = TextEditingController();

  // Function to verify user credentials
  Future<void> _handleLogin() async {
    String input = _identifierController.text.trim();
    String password = _passwordController.text.trim();

    if (input.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      String email = input;

      // 1. Check if the input is a name instead of an email
      if (!input.contains('@')) {
        var userQuery = await FirebaseFirestore.instance
            .collection('users')
            .where('name', isEqualTo: input)
            .limit(1)
            .get();

        if (userQuery.docs.isNotEmpty) {
          email = userQuery.docs.first.get('email');
        } else {
          throw FirebaseAuthException(
              code: 'user-not-found', message: "No user found with that name.");
        }
      }

      // 2. Verify credentials against Firebase Authentication
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 3. Navigate to Dashboard
      if (mounted) {
        Navigator.pop(context); // Remove loading spinner
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) Navigator.pop(context); // Remove loading spinner
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Login failed.")),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      debugPrint(e.toString());
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Strictly white background
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              children: [
                const SizedBox(height: 80),
                // 1. Logo
                Center(
                  child: Image.asset(
                    'assets/logo.jpg',
                    width: 180,
                    height: 180,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 60),

                // 2. Name or Email Input
                TextField(
                  controller: _identifierController,
                  decoration: const InputDecoration(
                    hintText: "name or email address",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF1A0B6B), width: 2),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF1A0B6B), width: 2.5),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // 3. Password Input
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: "password",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF1A0B6B), width: 2),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF1A0B6B), width: 2.5),
                    ),
                  ),
                ),
                const SizedBox(height: 60),

                // 4. Log In Button
                GestureDetector(
                  onTap: _handleLogin,
                  child: Container(
                    height: 55,
                    width: 240,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF29B6F6), Color(0xFF0288D1)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      "Log In",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}