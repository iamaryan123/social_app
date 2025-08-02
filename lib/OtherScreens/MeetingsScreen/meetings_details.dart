import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';

class MeetingsDetailsPage extends StatefulWidget {
  final String meetingId;

  const MeetingsDetailsPage({
    super.key,
    required this.meetingId,
  });

  @override
  State<MeetingsDetailsPage> createState() => _MeetingsDetailsPageState();
}

class _MeetingsDetailsPageState extends State<MeetingsDetailsPage> {
  final TextEditingController _meetingTitleController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _briefDescriptionController = TextEditingController();
  String? _priority;
  String? _status;

  bool _isLoading = true;

  // To store initial values for comparison
  Map<String, dynamic> _initialValues = {};

  @override
  void initState() {
    super.initState();
    _fetchMeetingDetails();
  }

  Future<void> _fetchMeetingDetails() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('meetings')
          .doc(widget.meetingId)
          .get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _initialValues = {
          'meetingTitle': data['meetingTitle'] ?? '',
          'date': data['date'] ?? '',
          'time': data['time'] ?? '',
          'location': data['location'] ?? '',
          'briefDescription': data['briefDescription'] ?? '',
          'priority': data['priority'] ?? '',
          'status': data['status'] ?? '',
        };

        _meetingTitleController.text = _initialValues['meetingTitle'];
        _dateController.text = _initialValues['date'];
        _timeController.text = _initialValues['time'];
        _locationController.text = _initialValues['location'];
        _briefDescriptionController.text = _initialValues['briefDescription'];
        _priority = _initialValues['priority'];
        _status = _initialValues['status'];
      }
    } catch (e) {
      print("Error fetching meeting details: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateLeadDetails() async {
    Map<String, dynamic> updatedValues = {
      'meetingTitle': _meetingTitleController.text,
      'date': _dateController.text,
      'time': _timeController.text,
      'location': _locationController.text,
      'briefDescription': _briefDescriptionController.text.isNotEmpty ? _briefDescriptionController.text : null,
      'priority': _priority ?? '',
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
          .collection('meetings')
          .doc(widget.meetingId)
          .update(updatedValues);

      showCustomToast(context, 'Meeting details updated successfully!');
      _initialValues = updatedValues; // Update initial values after successful save
    } catch (e) {
      showCustomToast(context, 'Failed to update meeting: $e');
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
          'Meeting Details',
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
                label: 'Meeting Title',
                controller: _meetingTitleController,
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
              CustomTextField(
                label: 'Location',
                controller: _locationController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Brief Description',
                controller: _briefDescriptionController,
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
                  DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                  DropdownMenuItem(value: 'Canceled', child: Text('Canceled')),
                  DropdownMenuItem(value: 'Rescheduled', child: Text('Rescheduled')),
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
