import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';

class TaskDetailsPage extends StatefulWidget {
  final String taskId;

  const TaskDetailsPage({
    super.key,
    required this.taskId,
  });

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  final TextEditingController _taskNameController = TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  String? _priority;
  String? _status;

  // Focus nodes
  final FocusNode _taskNameFocus = FocusNode();
  final FocusNode _ownerNameFocus = FocusNode();
  final FocusNode _fromDateFocus = FocusNode();
  final FocusNode _dueDateFocus = FocusNode();
  final FocusNode _contactFocus = FocusNode();

  bool _isLoading = true;
  List<String> _employees = []; // List of employee names
  List<String> _assignedEmployees = []; // Assigned employees

  Map<String, dynamic> _initialValues = {}; // For comparison

  @override
  void initState() {
    super.initState();
    _fetchTaskDetails();
  }

  Future<void> _fetchTaskDetails() async {
    try {
      // Fetch task details
      DocumentSnapshot taskDoc = await FirebaseFirestore.instance
          .collection('tasks')
          .doc(widget.taskId)
          .get();

      if (taskDoc.exists) {
        Map<String, dynamic> data = taskDoc.data() as Map<String, dynamic>;
        _initialValues = {
          'taskName': data['taskName'] ?? '',
          'ownerName': data['ownerName'] ?? '',
          'fromDate': data['fromDate'] ?? '',
          'dueDate': data['dueDate'] ?? '',
          'contact': data['contact'] ?? '',
          'priority': data['priority'] ?? '',
          'status': data['status'] ?? '',
          'assignedEmployees': List<String>.from(data['assignedEmployees'] ?? []),
        };

        _taskNameController.text = _initialValues['taskName'];
        _ownerNameController.text = _initialValues['ownerName'];
        _fromDateController.text = _initialValues['fromDate'];
        _dueDateController.text = _initialValues['dueDate'];
        _contactController.text = _initialValues['contact'];
        _priority = _initialValues['priority'];
        _status = _initialValues['status'];
        _assignedEmployees = List<String>.from(_initialValues['assignedEmployees']);
      }

      // Fetch employees
      QuerySnapshot employeeSnapshot =
      await FirebaseFirestore.instance.collection('employees').get();
      _employees = employeeSnapshot.docs
          .map((doc) => doc['name'] as String) // Assuming 'name' field exists
          .toList();
    } catch (e) {
      print("Error fetching task or employee details: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateTaskDetails() async {
    Map<String, dynamic> updatedValues = {
      'taskName': _taskNameController.text,
      'ownerName': _ownerNameController.text,
      'fromDate': _fromDateController.text,
      'dueDate': _dueDateController.text,
      'contact': _contactController.text,
      'priority': _priority ?? '',
      'status': _status ?? '',
      'assignedEmployees': _assignedEmployees,
    };

    if (const MapEquality().equals(_initialValues, updatedValues)) {
      showCustomToast(context, 'No fields have been edited.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('tasks')
          .doc(widget.taskId)
          .update(updatedValues);

      showCustomToast(context, 'Task details updated successfully!');
      _initialValues = updatedValues;
    } catch (e) {
      showCustomToast(context, 'Failed to update task: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Task Details',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF1B263B),
        automaticallyImplyLeading: false,
      ),
      backgroundColor: Colors.white,
      body: _isLoading
          ? const Center(child: CustomLoadingIndicator())
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              CustomTextField(
                label: 'Task Name',
                controller: _taskNameController,
                focusNode: _taskNameFocus,
                onFieldSubmitted: () =>
                    FocusScope.of(context).requestFocus(_ownerNameFocus),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Task Owner',
                controller: _ownerNameController,
                focusNode: _ownerNameFocus,
                onFieldSubmitted: () =>
                    FocusScope.of(context).requestFocus(_fromDateFocus),
              ),
              const SizedBox(height: 16),
              CustomDatePickerField(
                label: 'Initial Date',
                controller: _fromDateController,
              ),
              const SizedBox(height: 16),
              CustomDatePickerField(
                label: 'Deadline',
                controller: _dueDateController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Contact',
                controller: _contactController,
                focusNode: _contactFocus,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'Not Started', child: Text('Not Started')),
                  DropdownMenuItem(
                      value: 'In Progress', child: Text('In Progress')),
                  DropdownMenuItem(
                      value: 'Completed', child: Text('Completed')),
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
                ),
                items: const [
                  DropdownMenuItem(value: 'High', child: Text('High')),
                  DropdownMenuItem(
                      value: 'Medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'Low', child: Text('Low')),
                ],
                onChanged: (value) {
                  setState(() {
                    _priority = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _updateTaskDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B263B),
                ),
                child: const Text('Update'),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Assign Task',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                ),
                items: _employees.map((employee) {
                  return DropdownMenuItem(
                    value: employee,
                    child: CheckboxListTile(
                      title: Text(employee),
                      value: _assignedEmployees.contains(employee),
                      onChanged: (bool? value) {
                        setState(() {
                          if (value!) {
                            _assignedEmployees.add(employee);
                          } else {
                            _assignedEmployees.remove(employee);
                          }
                        });
                      },
                    ),
                  );
                }).toList(),
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
