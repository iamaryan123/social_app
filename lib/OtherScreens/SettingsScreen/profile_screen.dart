import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String _email = '';
  String _username = '';
  bool _isLoading = true;
  bool _isFirstNameEditable = false;
  bool _isLastNameEditable = false;
  bool _isPhoneEditable = false;
  bool _hasChanges = false;

  late String _originalFirstName;
  late String _originalLastName;
  late String _originalPhone;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        setState(() {
          _originalFirstName = userDoc['firstName'] ?? '';
          _originalLastName = userDoc['lastName'] ?? '';
          _originalPhone = userDoc['phone'] ?? '';

          _firstNameController.text = _originalFirstName;
          _lastNameController.text = _originalLastName;
          _phoneController.text = _originalPhone;

          _email = user.email ?? '';
          _username = userDoc['username'] ?? '';
          _isLoading = false;
        });

        _firstNameController.addListener(_checkForChanges);
        _lastNameController.addListener(_checkForChanges);
        _phoneController.addListener(_checkForChanges);
      }
    } catch (e) {
      print('Error fetching user profile: $e');
    }
  }

  void _checkForChanges() {
    setState(() {
      _hasChanges = _firstNameController.text != _originalFirstName ||
          _lastNameController.text != _originalLastName ||
          _phoneController.text != _originalPhone;
    });
  }

  Future<void> _updateUserProfile() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isLoading = true; // Show loading indicator while updating
    });

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'phone': _phoneController.text,
      });

      setState(() {
        // Update original values to new ones
        _originalFirstName = _firstNameController.text;
        _originalLastName = _lastNameController.text;
        _originalPhone = _phoneController.text;

        // Set changes to false as data is updated
        _hasChanges = false;

        // Set fields back to editable state
        _isFirstNameEditable = false;
        _isLastNameEditable = false;
        _isPhoneEditable = false;
        _isLoading = false; // Hide loading indicator
      });

      showCustomToast(context, 'Profile updated successfully!');

    } catch (e) {
      setState(() {
        _isLoading = false; // Hide loading indicator
      });
      showCustomToast(context, 'Error updating profile: $e');

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B263B),
        automaticallyImplyLeading: false, // Hides the back icon
      ),
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CustomLoadingIndicator(
      ))
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center( // Centering the content
          child: ListView(
            children: [
              const SizedBox(height: 30),
              CircleAvatar(
                radius: 50,
                backgroundImage: const AssetImage('assets/images/def_prf.png'),
                backgroundColor: Colors.grey.shade300,
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/def_prf.png',
                    fit: BoxFit.cover,
                    width: 100,
                    height: 100,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildEditableField(
                controller: _firstNameController,
                label: 'First Name',
                isEditable: _isFirstNameEditable,
                onEditPressed: () {
                  setState(() {
                    _isFirstNameEditable = !_isFirstNameEditable;
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildEditableField(
                controller: _lastNameController,
                label: 'Last Name',
                isEditable: _isLastNameEditable,
                onEditPressed: () {
                  setState(() {
                    _isLastNameEditable = !_isLastNameEditable;
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildEditableField(
                controller: _phoneController,
                label: 'Phone',
                isEditable: _isPhoneEditable,
                onEditPressed: () {
                  setState(() {
                    _isPhoneEditable = !_isPhoneEditable;
                  });
                },
              ),
              const SizedBox(height: 10),
              _buildReadOnlyField(label: 'Email', value: _email),
              const SizedBox(height: 10),
              _buildReadOnlyField(label: 'Username', value: _username),
              const SizedBox(height: 20),

              // Update button will be visible after changes
              if (_hasChanges || true) // Ensure button shows after any edit
                Center(
                  child: IntrinsicWidth(
                    child: SizedBox(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: _updateUserProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B263B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: const Text(
                          'Update Profile',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditableField({
    required TextEditingController controller,
    required String label,
    required bool isEditable,
    required VoidCallback onEditPressed,
  }) {
    return TextField(
      controller: controller,
      readOnly: !isEditable,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          icon: Icon(
            isEditable ? Icons.check : Icons.edit,
            color: const Color(0xFF003366),
          ),
          onPressed: onEditPressed,
        ),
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
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    bool isClickable = false,
  }) {
    return TextField(
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: isClickable
            ? const Icon(Icons.arrow_forward, color: Color(0xFF003366))
            : null,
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
      controller: TextEditingController(text: value),
    );
  }
}