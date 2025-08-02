import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';

class DealsDetailsPage extends StatefulWidget {
  final String dealId;

  const DealsDetailsPage({
    super.key,
    required this.dealId,
  });

  @override
  State<DealsDetailsPage> createState() => _DealsDetailsPageState();
}

class _DealsDetailsPageState extends State<DealsDetailsPage> {
  final TextEditingController _dealNameController = TextEditingController();
  final TextEditingController _dealValueController = TextEditingController();
  final TextEditingController _closeDateController = TextEditingController();
  final TextEditingController _associatedContactController = TextEditingController();
  final TextEditingController _assignedToController = TextEditingController();
  String? _priority;
  String? _status;
  String? _stage;

  bool _isLoading = true;

  // To store initial values for comparison
  Map<String, dynamic> _initialValues = {};

  @override
  void initState() {
    super.initState();
    _fetchDealDetails();
  }

  Future<void> _fetchDealDetails() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('deals')
          .doc(widget.dealId)
          .get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _initialValues = {
          'dealName': data['dealName'] ?? '',
          'dealValue': data['dealValue'] ?? '',
          'closeDate': data['closeDate'] ?? '',
          'associatedContact': data['associatedContact'] ?? '',
          'assignedTo': data['assignedTo'] ?? '',
          'priority': data['priority'] ?? '',
          'status': data['status'] ?? '',
          'stage': data['stage'] ?? '',
        };

        _dealNameController.text = _initialValues['dealName'];
        _dealValueController.text = _initialValues['dealValue'];
        _closeDateController.text = _initialValues['closeDate'];
        _associatedContactController.text = _initialValues['associatedContact'];
        _assignedToController.text = _initialValues['assignedTo'];
        _priority = _initialValues['priority'];
        _status = _initialValues['status'];
        _stage = _initialValues['stage'];
      }
    } catch (e) {
      print("Error fetching deal details: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateLeadDetails() async {
    Map<String, dynamic> updatedValues = {
      'dealName': _dealNameController.text,
      'dealValue': _dealValueController.text,
      'closeDate': _closeDateController.text,
      'associatedContact': _associatedContactController.text.isNotEmpty ? _associatedContactController.text : null,
      'assignedTo': _assignedToController.text.isNotEmpty ? _assignedToController.text : null,
      'priority': _priority ?? '',
      'status': _status ?? '',
      'stage': _stage ?? '',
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
          .collection('deals')
          .doc(widget.dealId)
          .update(updatedValues);

      showCustomToast(context, 'Deal details updated successfully!');
      _initialValues = updatedValues; // Update initial values after successful save
    } catch (e) {
      showCustomToast(context, 'Failed to update deal: $e');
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
          'Deal Details',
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
                label: 'Deal Name',
                controller: _dealNameController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Deal Value',
                controller: _dealValueController,
              ),
              const SizedBox(height: 16),
              CustomDatePickerField(
                label: 'Closed Date',
                controller: _closeDateController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Associated Contact',
                controller: _associatedContactController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Assigned To',
                controller: _assignedToController,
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
                  DropdownMenuItem(value: 'Open', child: Text('Open')),
                  DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                  DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                ],
                onChanged: (value) {
                  setState(() {
                    _status = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: InputDecoration(
                  labelText: 'Priority',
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
                  DropdownMenuItem(value: 'High', child: Text('High')),
                  DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'Low', child: Text('Low')),
                ],
                onChanged: (value) {
                  setState(() {
                    _priority = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _stage,
                decoration: InputDecoration(
                  labelText: 'Stage',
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
                  DropdownMenuItem(value: 'Prospecting', child: Text('Prospecting')),
                  DropdownMenuItem(value: 'Negotiation', child: Text('Negotiation')),
                  DropdownMenuItem(value: 'Closed-Won', child: Text('Closed-Won')),
                  DropdownMenuItem(value: 'Closed-Lost', child: Text('Closed-Lost')),
                ],
                onChanged: (value) {
                  setState(() {
                    _stage = value;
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
