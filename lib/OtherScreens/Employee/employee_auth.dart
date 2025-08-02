import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:social_app/Utils/prefs.dart';

import '../../CustomWidgets/loading_indicator.dart';
import '../../MainScreens/dashboard_page.dart';
import '../../MainScreens/login_page.dart';
import '../../Utils/utils.dart';

class EmployeeSignupPage extends StatefulWidget {
  @override
  _EmployeeSignupPageState createState() => _EmployeeSignupPageState();
}

class _EmployeeSignupPageState extends State<EmployeeSignupPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController positionController = TextEditingController();
  final TextEditingController employeeIdController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  bool _obscureText = true;

  // FocusNodes for managing focus between text fields
  final FocusNode _userNameFocusNode = FocusNode();
  final FocusNode _phoneNoFocusNode = FocusNode();
  final FocusNode _employeidFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  void dispose() {
    nameController.dispose();
    positionController.dispose();
    employeeIdController.dispose();
    emailController.dispose();
    passwordController.dispose();
    _userNameFocusNode.dispose();
    _phoneNoFocusNode.dispose();
    _employeidFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Employee Signup")),
      body: Center(
        child: SingleChildScrollView(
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
              _buildTextField(nameController, _userNameFocusNode, _phoneNoFocusNode, "Username", Icons.person),
              // const SizedBox(height: 20),
              // _buildTextField(positionController, _phoneNoFocusNode, _employeidFocusNode, "Phone Number", Icons.phone),
              const SizedBox(height: 20),
              _buildTextField(employeeIdController, _employeidFocusNode, _emailFocusNode, "Employee ID", Icons.card_membership),
              const SizedBox(height: 20),
              _buildTextField(emailController, _emailFocusNode, _passwordFocusNode, "Email", Icons.email),
              const SizedBox(height: 20),
              _buildPasswordField(),
              const SizedBox(height: 30),
              _isLoading
                  ? const CustomLoadingIndicator()
                  : _buildSignupButton(context),
              const SizedBox(height: 20),
              _buildLoginRedirect()
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, FocusNode focusNode, FocusNode nextFocusNode, String hintText, IconData icon) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onEditingComplete: () => requestFocus(nextFocusNode, context),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: hintText,
        prefixIcon: Icon(icon, color: const Color(0xFF1B263B)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30.0), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(color: Color(0xFF1B263B), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(color: Color(0xFF003366), width: 2.0),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return StatefulBuilder(
      builder: (context, setState) {
        return TextField(
          controller: passwordController,
          obscureText: _obscureText,
          focusNode: _passwordFocusNode,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            hintText: "Password",
            prefixIcon: const Icon(Icons.lock, color: Color(0xFF1B263B)),
            suffixIcon: IconButton(
              icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
              color: const Color(0xFF1B263B),
              onPressed: () => setState(() => _obscureText = !_obscureText),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(30.0), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: const BorderSide(color: Color(0xFF1B263B), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: const BorderSide(color: Color(0xFF003366), width: 2.0),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSignupButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          padding: const EdgeInsets.all(0),
        ),
        onPressed: () => _handleSignup(context),
        child: Ink(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: const Color(0xFF1B263B)),
          child: Container(
            alignment: Alignment.center,
            child: const Text(
              "Sign Up",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginRedirect() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Already have an account?", style: TextStyle(color: Colors.black)),
        TextButton(
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginPage()));
          },
          child: const Text("Log In", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Future<void> _handleSignup(BuildContext context) async {
    String name = nameController.text.trim();
    String employeeId = employeeIdController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (name.isEmpty || employeeId.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required!")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Check if the user exists in Firestore
      QuerySnapshot query = await FirebaseFirestore.instance
          .collection('employees')
          .where('employeeId', isEqualTo: employeeId)
          .where('email', isEqualTo: email)
          .get();

      if (query.docs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Invalid credentials. Please check your details.")),
        );
        return;
      }

      DocumentSnapshot employeeDoc = query.docs.first;

      // Check if the user already has a Firebase account
      try {
        await _auth.signInWithEmailAndPassword(email: email, password: password);

        // Successful login
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login successful!")),
        );

        // Make sure the employee ID is valid and log the result
        String employeeId = employeeDoc.id;
        print("Employee ID: $employeeId"); // Debugging line

        // Save the employee ID to preferences
        if (employeeId != null && employeeId.isNotEmpty) {
          await PrefsService.saveEmployeeId(employeeId);
          print("Employee ID saved: $employeeId"); // Debugging line
        } else {
          print("Invalid Employee ID: $employeeId");
        }

        // Navigate to Dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardPage()),
        );

      } catch (e) {
        if (e is FirebaseAuthException && e.code == 'invalid-credential') {
          // User doesn't have a Firebase account yet - Sign them up
          await _auth.createUserWithEmailAndPassword(email: email, password: password);

          // Update Firestore with the new user password securely (optional)
          await FirebaseFirestore.instance
              .collection('employees')
              .doc(employeeDoc.id)
              .set({'passwordSet': true}, SetOptions(merge: true));

          // Save the employee ID to preferences
          await PrefsService.saveEmployeeId(employeeDoc.id);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Signup successful!")),
          );

          // Navigate to Dashboard
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardPage()),
          );
        } else if (e == 'wrong-password') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Incorrect password. Please try again.")),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("An error occurred: ${e}")),
          );
        }
      }

  } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

}
