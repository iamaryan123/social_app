import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';

class CallsDetailsPage extends StatefulWidget {
  final String callId;

  const CallsDetailsPage({
    super.key,
    required this.callId,
  });

  @override
  State<CallsDetailsPage> createState() => _CallsDetailsPageState();
}

class _CallsDetailsPageState extends State<CallsDetailsPage> {
  final TextEditingController _callTitleController = TextEditingController();
  final TextEditingController _participantController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  String? _priority;
  String? _status;
  String? _type;

  bool _isLoading = true;

  // To store initial values for comparison
  Map<String, dynamic> _initialValues = {};

  @override
  void initState() {
    super.initState();
    _fetchCallDetails();
  }

  Future<void> _fetchCallDetails() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('calls')
          .doc(widget.callId)
          .get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _initialValues = {
          'callTitle': data['callTitle'] ?? '',
          'participant': data['participant'] ?? '',
          'date': data['date'] ?? '',
          'time': data['time'] ?? '',
          'priority': data['priority'] ?? '',
          'status': data['status'] ?? '',
          'callType': data['callType'] ?? '',
        };

        _callTitleController.text = _initialValues['callTitle'];
        _participantController.text = _initialValues['participant'];
        _dateController.text = _initialValues['date'];
        _timeController.text = _initialValues['time'];
        _priority = _initialValues['priority'];
        _status = _initialValues['status'];
        _type = _initialValues['callType'];
      }
    } catch (e) {
      print("Error fetching call details: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateLeadDetails() async {
    Map<String, dynamic> updatedValues = {
      'callTitle': _callTitleController.text,
      'participant': _participantController.text,
      'date': _dateController.text,
      'time': _timeController.text,
      'priority': _priority ?? '',
      'status': _status ?? '',
      'callType': _type ?? '',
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
          .collection('calls')
          .doc(widget.callId)
          .update(updatedValues);

      showCustomToast(context, 'Call details updated successfully!');
      _initialValues = updatedValues; // Update initial values after successful save
    } catch (e) {
      showCustomToast(context, 'Failed to update call: $e');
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
          'Call Details',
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
                label: 'Call Title',
                controller: _callTitleController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Participant',
                controller: _participantController,
              ),
              const SizedBox(height: 16),
              CustomDatePickerField(
                label: 'Date',
                controller: _dateController,
              ),
              const SizedBox(height: 16),
              CustomTimePickerField(
                label: 'Time',
                controller: _timeController,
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
                  DropdownMenuItem(value: 'Scheduled', child: Text('Scheduled')),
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
                value: _type,
                decoration: InputDecoration(
                  labelText: 'Call Type',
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
                  DropdownMenuItem(value: 'Audio', child: Text('Audio')),
                  DropdownMenuItem(value: 'Video', child: Text('Video')),
                  DropdownMenuItem(value: 'Conference', child: Text('Conference')),
                ],
                onChanged: (value) {
                  setState(() {
                    _type = value;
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