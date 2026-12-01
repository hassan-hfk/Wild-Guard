import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:wild_guard/utils/validation_utils.dart';
import 'dart:async';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> showSequentialToasts(List<String> messages) async {
    for (var message in messages) {
      Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.TOP,
        backgroundColor: Colors.white,
        textColor: const Color(0xFF9A5525),
        fontSize: 16.0,
      );
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  Future<void> _handleLogin() async {
  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();

  List<String> validationErrors = [];
  if (email.isEmpty) {
    validationErrors.add("Email field is required");
  } else if (!ValidationUtils.isValidEmail(email)) {
    validationErrors.add("Invalid email format");
  }

  if (password.isEmpty) {
    validationErrors.add("Password field is required");
  } else if (!ValidationUtils.isValidPassword(password)) {
    validationErrors.add(
      "Password must be at least 8 characters with uppercase, number, and special character",
    );
  }

  if (validationErrors.isNotEmpty) {
    await showSequentialToasts(validationErrors);
    return;
  }

  if (!mounted) return;
  setState(() => _isLoading = true);

  try {
    debugPrint('Attempting login with email: $email');
    final UserCredential userCredential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password)
        .timeout(const Duration(seconds: 30));

    debugPrint('Login successful for: ${userCredential.user?.email}');

    if (userCredential.user?.emailVerified ?? false) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      await _handleUnverifiedEmail(userCredential.user!);
    }
  } on FirebaseAuthException catch (e) {
    debugPrint('FirebaseAuth Error: ${e.code}');
    String errorMessage = "Login failed. Please try again.";

    switch (e.code) {
      case 'user-not-found':
        errorMessage = "No user found for that email.";
        break;
      case 'wrong-password':
        errorMessage = "Wrong password provided.";
        break;
      case 'too-many-requests':
        errorMessage = "Too many attempts. Try again later.";
        break;
      case 'network-request-failed':
        errorMessage = "Network error. Check your connection.";
        break;
    }

    await showSequentialToasts([errorMessage]);
  } on TimeoutException {
    debugPrint('Login timeout');
    await showSequentialToasts(["Connection timed out. Please try again."]);
  } catch (e) {
    debugPrint('Unexpected error: $e');
    await showSequentialToasts(["An unexpected error occurred"]);
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}

  Future<void> _handleUnverifiedEmail(User user) async {
    await showSequentialToasts(["Email not verified"]);

    final resend = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Email Not Verified"),
        content: const Text("Would you like to resend the verification email?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Resend"),
          ),
        ],
      ),
    );

    if (resend == true) {
      try {
        await user.sendEmailVerification();
        await showSequentialToasts(["Verification email sent"]);
      } catch (e) {
        debugPrint('Error sending verification: $e');
        await showSequentialToasts(["Failed to send verification email"]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.45,
            child: Image.asset("assets/images/Lion.png", fit: BoxFit.cover),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.45,
            child: Container(color: Colors.black.withOpacity(0.3)),
          ),
          Positioned(
            top: screenHeight * 0.1,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeInAnimation,
              child: Column(
                children: const [
                  Text(
                    "Welcome to",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Wild Guard",
                    style: TextStyle(
                      color: Color(0xFF9A5525),
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      shadows: [
                        Shadow(
                          blurRadius: 5,
                          color: Colors.black,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: screenHeight * 0.38,
            left: 0,
            right: 0,
            bottom: 0,
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: const BoxDecoration(
                  color: Color(0xFF9A5525),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Login",
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Image.asset(
                            'assets/icon/paw.png',
                            width: 40,
                            height: 40,
                            color: Colors.white,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _buildInputDecoration("Enter Email"),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: _buildInputDecoration("Enter Password").copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.black54,
                            ),
                            onPressed: () {
                              setState(() => _obscurePassword = !_obscurePassword);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: _buttonStyle(),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF9A5525),
                                  ),
                                )
                              : const Text(
                                  "Next",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Color(0xFF9A5525),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/forgot_password');
                          },
                          child: const Text(
                            "Forgot password?",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black54),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
