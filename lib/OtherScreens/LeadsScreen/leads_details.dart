import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';

class LeadsDetailsPage extends StatefulWidget {
  final String leadId;

  const LeadsDetailsPage({
    super.key,
    required this.leadId,
  });

  @override
  State<LeadsDetailsPage> createState() => _LeadsDetailsPageState();
}

class _LeadsDetailsPageState extends State<LeadsDetailsPage> {
  final TextEditingController _leadNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _leadSourceController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  String? _status;

  bool _isLoading = true;

  // To store initial values for comparison
  Map<String, dynamic> _initialValues = {};

  @override
  void initState() {
    super.initState();
    _fetchLeadDetails();
  }

  Future<void> _fetchLeadDetails() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('leads')
          .doc(widget.leadId)
          .get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _initialValues = {
          'leadName': data['leadName'] ?? '',
          'phone': data['phone'] ?? '',
          'leadSource': data['leadSource'] ?? '',
          'email': data['email'] ?? '',
          'location': data['location'] ?? '',
          'status': data['status'] ?? '',
        };

        _leadNameController.text = _initialValues['leadName'];
        _phoneController.text = _initialValues['phone'];
        _leadSourceController.text = _initialValues['leadSource'];
        _emailController.text = _initialValues['email'];
        _locationController.text = _initialValues['location'];
        _status = _initialValues['status'];
      }
    } catch (e) {
      print("Error fetching lead details: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateLeadDetails() async {
    Map<String, dynamic> updatedValues = {
      'leadName': _leadNameController.text,
      'phone': _phoneController.text,
      'email': _emailController.text.isNotEmpty ? _emailController.text : null,
      'leadSource': _leadSourceController.text,
      'location': _locationController.text,
      'status': _status ?? '',
    };

    if (const MapEquality().equals(_initialValues, updatedValues)) {
      showCustomToast(context, 'No fields have been edited.');
      return;
    }

    setState(() {
      _isLoading = true; // Show loading indicator
    });

    try {
      await FirebaseFirestore.instance
          .collection('leads')
          .doc(widget.leadId)
          .update(updatedValues);

      showCustomToast(context, 'Lead details updated successfully!');
      _initialValues = updatedValues; // Update initial values after successful save
    } catch (e) {
      showCustomToast(context, 'Failed to update lead: $e');
    } finally {
      setState(() {
        _isLoading = false; // Hide loading indicator
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Lead Details',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF1B263B),
        automaticallyImplyLeading: false, // Hides the back icon
      ),
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(
        child: CustomLoadingIndicator(
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              CustomTextField(
                label: 'Lead Name',
                controller: _leadNameController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Phone',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Lead Source',
                controller: _leadSourceController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Location',
                controller: _locationController,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: InputDecoration(
                  labelText: 'Status',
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
                items: const [
                  DropdownMenuItem(value: 'New', child: Text('New')),
                  DropdownMenuItem(value: 'Contacted', child: Text('Contacted')),
                  DropdownMenuItem(value: 'Qualified', child: Text('Qualified')),
                  DropdownMenuItem(value: 'Lost', child: Text('Lost')),
                ],
                onChanged: (value) {
                  setState(() {
                    _status = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 200,
                child: _isLoading
                    ? ElevatedButton(
                  onPressed: null, // Disable button during loading
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B263B),
                  ),
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 2.0,
                    ),
                  ),
                )
                    : ElevatedButton(
                  onPressed: _updateLeadDetails,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B263B),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Update'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
