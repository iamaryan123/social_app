import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/MainScreens/login_page.dart';
import 'package:social_app/MainScreens/complete_profile.dart';

import '../Utils/utils.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _userNameFocusNode = FocusNode();
  final FocusNode _phoneNoFocusNode = FocusNode();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  bool _obscureText = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _phoneController.dispose();
    _passwordFocusNode.dispose();
    _usernameController.dispose();
    _userNameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    String username = _usernameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text;
    String phone = _phoneController.text.trim();

    // Check if fields are empty
    if (username.isEmpty) {
      showCustomToast(context, 'Username is required.');
      return;
    } else if (email.isEmpty) {
      showCustomToast(context, 'Email is required.');
      return;
    } else if (phone.isEmpty) {
      showCustomToast(context, 'Phone number is required.');
      return;
    } else if (password.isEmpty) {
      showCustomToast(context, 'Password is required.');
      return;
    } else if (password.length < 6) {
      showCustomToast(context, 'Password must be at least 6 characters long.');
      return;
    }

    // Validate email format
    if (!RegExp(r'^[a-zA-Z0-9._]+@gmail\.com$').hasMatch(email)) {
      showCustomToast(context, 'Please enter a valid Gmail address.');

      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Check for uniqueness of username, email, and phone
      QuerySnapshot usernameQuery = await _firestore
          .collection('users')
          .where('username', isEqualTo: username)
          .get();
      QuerySnapshot emailQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();
      QuerySnapshot phoneQuery = await _firestore
          .collection('users')
          .where('phone', isEqualTo: phone)
          .get();

      if (usernameQuery.docs.isNotEmpty) {
        showCustomToast(context, 'Username is already in use.');
      } else if (emailQuery.docs.isNotEmpty) {
        showCustomToast(context, 'Email is already in use.');
      } else if (phoneQuery.docs.isNotEmpty) {
        showCustomToast(context, 'Phone number is already in use.');
      } else {
        // Create user with Firebase Auth
        UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Save user info in Firestore
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'username': username,
          'email': email,
          'phone': phone,
          'uid': userCredential.user!.uid,
          'firstName': null,
          'lastName': null,
          'profilePicture': null,
        });

        showCustomToast(context, 'Account created successfully!');

        // Navigate to Dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SetInfoPage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      showCustomToast(context, 'An error occurred: $e');

    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,// Prevent content from being pushed up when the keyboard appears
      body:Center( child:
      SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Create Account",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B263B),
                ),
              ),
              const SizedBox(height: 40),

              TextField(
                controller: _usernameController,
                focusNode: _userNameFocusNode,
                onEditingComplete: ()=> requestFocus(_phoneNoFocusNode, context),

                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Username",
                  prefixIcon: const Icon(Icons.person, color: Color(0xFF1B263B)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF1B263B),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF003366),
                      width: 2.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                focusNode: _phoneNoFocusNode,
                onEditingComplete: ()=> requestFocus(_emailFocusNode, context),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Phone Number",
                  prefixIcon: const Icon(Icons.phone, color: Color(0xFF1B263B)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF1B263B),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF003366),
                      width: 2.0,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                focusNode: _emailFocusNode,
                onEditingComplete: ()=> requestFocus(_passwordFocusNode, context),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Email",
                  prefixIcon: const Icon(Icons.email, color: Color(0xFF1B263B)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF1B263B),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF003366),
                      width: 2.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // _PasswordField(passwordController: _passwordController,),
              StatefulBuilder(builder: (context, initState) {
                  

                return TextField(
                  controller: _passwordController,
                  obscureText: _obscureText,
                  focusNode: _passwordFocusNode,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Password",
                    prefixIcon: const Icon(Icons.lock, color: Color(0xFF1B263B)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off : Icons.visibility,
                        color: const Color(0xFF1B263B),
                      ),
                      onPressed: () {
                        initState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.0),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.0),
                      borderSide: const BorderSide(
                        color: Color(0xFF1B263B),
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.0),
                      borderSide: const BorderSide(
                        color: Color(0xFF003366),
                        width: 2.0,
                      ),
                    ),
                  ),
                );
              }

              ),
              const SizedBox(height: 30),

              _isLoading
                  ? const CustomLoadingIndicator(
              )
                  : SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.all(0),
                  ),
                  onPressed: _signUp,
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: const Color(0xFF1B263B),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Text(
                        "Sign Up",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Already Have an Account
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Already have an account?",
                    style: TextStyle(color: Colors.black),
                  ),
                  TextButton(
                    onPressed: () {
                      // Navigate to LoginPage
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginPage()),
                      );
                    },
                    child: const Text(
                      "Log In",
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

// class _PasswordField extends StatefulWidget {
//   final TextEditingController passwordController;
//   const _PasswordField({super.key, required this.passwordController});
//
//   @override
//   __PasswordFieldState createState() => __PasswordFieldState();
// }
//
// class __PasswordFieldState extends State<_PasswordField> {
//   bool _obscureText = true;
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//
//       ],
//     );
//   }
// }