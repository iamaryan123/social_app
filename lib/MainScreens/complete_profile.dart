import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/Utils/utils.dart';
import 'dashboard_page.dart';

class SetInfoPage extends StatefulWidget {
  const SetInfoPage({super.key});

  @override
  _SetInfoPageState createState() => _SetInfoPageState();
}

class _SetInfoPageState extends State<SetInfoPage> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FocusNode _firstNameFocusNode = FocusNode();
  final FocusNode _lastNameFocusNode = FocusNode();

  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _saveInfo() async {
    // Trim and fetch inputs
    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String defaultProfilePicture = 'assets/images/def_prf.png';

    // Validate input
    if (firstName.isEmpty) {
      showCustomToast(context, 'First name is required.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      User? user = _auth.currentUser;

      // Check if user is logged in
      if (user?.email == null) {
        throw Exception("User not logged in or email is null.");
      }

      // Fetch employees data
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('employees')
          .where('email', isEqualTo: user!.email)
          .get();

      // Check if any employees exist
      if (querySnapshot.docs.isEmpty) {
        throw Exception("No employees found.");
      }

      // Loop through all employees in the query
      for (var doc in querySnapshot.docs) {
        String employeeId = doc['employeeId']; // Access employeeId from each document

        // Save user information for each employee
        await FirebaseFirestore.instance.collection('users').doc(employeeId).update({
          'firstName': firstName,
          'lastName': lastName,
          'profilePicture': defaultProfilePicture,
        });
      }

      // Navigate to Dashboard after processing all employees
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardPage()),
      );
    } catch (e) {
      // Show error message
      showCustomToast(context, 'Error saving info: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: false, // Prevent content from being pushed up when the keyboard appears
      appBar: AppBar(
        title: const Text("Complete Your Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B263B), // Set app bar color
        automaticallyImplyLeading: false, // Hides the back icon
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: const AssetImage('assets/images/def_prf.png'), // Default placeholder
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _firstNameController,
                  focusNode: _firstNameFocusNode,
                  onEditingComplete: ()=> requestFocus(_lastNameFocusNode, context),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "First Name",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.0),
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
                const SizedBox(height: 24),
                TextField(
                  controller: _lastNameController,
                  focusNode: _lastNameFocusNode,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Last Name",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.0),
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
                const SizedBox(height: 28),
                _isLoading
                    ? const CustomLoadingIndicator()
                    : ElevatedButton(
                  onPressed: _saveInfo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B263B), // Set the button color to blue
                  ),
                  child: const Text(
                    "Save and Proceed",
                    style: TextStyle(
                      color: Colors.white, // Set the text color to white
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}