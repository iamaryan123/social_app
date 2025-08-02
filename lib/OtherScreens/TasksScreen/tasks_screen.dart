import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:multi_select_flutter/chip_display/multi_select_chip_display.dart';
import 'package:multi_select_flutter/dialog/multi_select_dialog_field.dart';
import 'package:multi_select_flutter/util/multi_select_item.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomCards/other_lists_card.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/search_bar.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/OtherScreens/TasksScreen/task_details.dart';

import '../../Utils/prefs.dart';
import '../../Utils/utils.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _searchQuery = ''; // For storing the search input
  final taskNameController = TextEditingController();
  final ownerNameController = TextEditingController();
  final contactController = TextEditingController();
  final fromDateController = TextEditingController();
  final dueDateController = TextEditingController();
  final taskNameFocusNode= FocusNode();
  final ownerNameFocusNode = FocusNode();
  final contactFocusNode = FocusNode();
  final fromDateFocusNode= FocusNode();
  final dueDateFocusNode = FocusNode();
  String? priority;
  String? status;


  Future<List<Map<String, String>>> getEmployees() async {
    List<Map<String, String>> employees = [];

    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('employees')  // Assuming 'employees' is your collection
          .get();

      for (var doc in querySnapshot.docs) {
        String employeeName = doc['name'] ?? '';
        String employeeId = doc['employeeId'] ?? '';
        employees.add({
          'name': employeeName,
          'id': employeeId,
        });
      }
    } catch (e) {
      print("Error fetching employees: $e");
    }

    return employees;
  }


  List<Map<String, String>> employees = []; // To store employee list
  List<String>? selectedEmployeeIds; // Store selected employee ID

  @override
  void initState() {
    super.initState();
    // Fetch employees when the screen loads
    getEmployees().then((empList) {
      setState(() {
        employees = empList;
      });
    });
    _loadEmployeeId();

  }

  String _employeeId = '';


  // Load employee ID from shared preferences
  void _loadEmployeeId() async {
    String? employeeId = await PrefsService.getEmployeeId();
    if (employeeId != null) {
      setState(() {
        _employeeId = employeeId;
      });
    }
  }

  // Save a new employee ID to shared preferences
  void _saveEmployeeId(String newEmployeeId) async {
    await PrefsService.saveEmployeeId(newEmployeeId);
    setState(() {
      _employeeId = newEmployeeId;
    });
  }





  @override
  void dispose() {
    taskNameController.dispose();
    ownerNameController.dispose();
    contactController.dispose();
    fromDateController.dispose();
    dueDateController.dispose();
    taskNameFocusNode.dispose();
    ownerNameFocusNode.dispose();
    contactFocusNode.dispose();
    fromDateFocusNode.dispose();
    dueDateFocusNode.dispose();
    super.dispose();
  }

  Future<void> _updateTaskStatus(String taskId, String newStatus) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissal by tapping outside
      builder: (BuildContext context) {
        return const Center(
          child: CustomLoadingIndicator(
          ),
        );
      },
    );

    try {
      // Update task status in Firestore
      await FirebaseFirestore.instance.collection('tasks').doc(taskId).update({
        'status': newStatus,
      });

      // Wait a moment to ensure the loading dialog is displayed before dismissing it
      await Future.delayed(const Duration(milliseconds: 500));

      // Dismiss loading indicator
      Navigator.pop(context);

      // Show success message
      showCustomToast(context, 'Task status updated successfully!');
    } catch (e) {
      // Dismiss loading indicator
      Navigator.pop(context);

      // Show error message
      showCustomToast(context, 'Failed to update task status: $e');
    }
  }


  // Existing saveTask method
  Future<void> saveTask() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final taskName = taskNameController.text.trim();
      final taskOwner = ownerNameController.text.trim();
      final contact = contactController.text.trim();
      final fromDate = fromDateController.text.trim();
      final dueDate = dueDateController.text.trim();

      if (taskName.isEmpty ||
          taskOwner.isEmpty ||
          contact.isEmpty ||
          fromDate.isEmpty ||
          dueDate.isEmpty ||
          selectedEmployeeIds == null) {
        showCustomToast(context, 'Please fill all the required fields');
        return;
      }

      // Check for duplicate tasks in the `tasks` collection
      final querySnapshot = await FirebaseFirestore.instance
          .collection('tasks')
          .where('uid', isEqualTo: user.uid)
          .where('taskName', isEqualTo: taskName)
          .where('taskOwner', isEqualTo: taskOwner)
          .where('contact', isEqualTo: contact)
          .where('fromDate', isEqualTo: fromDate)
          .where('dueDate', isEqualTo: dueDate)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        showCustomToast(context, 'Task with the same details and date already exists.');
        return;
      }

      // Create the task in the `tasks` collection (main collection)
      final taskRef = FirebaseFirestore.instance.collection('tasks').doc(); // Task reference
      await taskRef.set({
        'taskName': taskName,
        'taskOwner': taskOwner,
        'contact': contact,
        'fromDate': fromDate,
        'dueDate': dueDate,
        'priority': priority ?? 'Medium',
        'status': status ?? 'Not Started',
        'assignedEmployeeId': selectedEmployeeIds,
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Now, for each selected employee, save the task in their individual `tasks` subcollection
      WriteBatch batch = FirebaseFirestore.instance.batch();

      for (String employeeId in selectedEmployeeIds!) {
        final employeeTaskRef = FirebaseFirestore.instance
            .collection('employees')
            .doc(employeeId)
            .collection('tasks')  // Employee-specific subcollection
            .doc(taskRef.id);  // Use the same task ID to reference the task

        batch.set(employeeTaskRef, {
          'taskName': taskName,
          'taskOwner': taskOwner,
          'contact': contact,
          'fromDate': fromDate,
          'dueDate': dueDate,
          'priority': priority ?? 'Medium',
          'status': status ?? 'Not Started',
          'uid': user.uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // Commit the batch to save task in both the `tasks` collection and employee's subcollection
      await batch.commit();

      showCustomToast(context, 'Task added successfully!');
      // Clear all fields
      taskNameController.clear();
      ownerNameController.clear();
      contactController.clear();
      fromDateController.clear();
      dueDateController.clear();
      setState(() {
        priority = null;
        status = null;
        selectedEmployeeIds = null;
      });

      Navigator.pop(context);
    } catch (e) {
      showCustomToast(context, 'Failed to save task: $e');
    }
  }

  // Future<void> saveTask() async {
  //   try {
  //     final user = FirebaseAuth.instance.currentUser;
  //     if (user == null) return;
  //
  //     final taskName = taskNameController.text.trim();
  //     final taskOwner = ownerNameController.text.trim();
  //     final contact = contactController.text.trim();
  //     final fromDate = fromDateController.text.trim();
  //     final dueDate = dueDateController.text.trim();
  //
  //     if (taskName.isEmpty ||
  //         taskOwner.isEmpty ||
  //         contact.isEmpty ||
  //         fromDate.isEmpty ||
  //         dueDate.isEmpty ||
  //         selectedEmployeeIds == null) {
  //       showCustomToast(context, 'Please fill all the required fields');
  //       return;
  //     }
  //
  //     // Check for duplicate tasks
  //     final querySnapshot = await FirebaseFirestore.instance
  //         .collection('tasks')
  //         .where('uid', isEqualTo: user.uid)
  //         .where('taskName', isEqualTo: taskName)
  //         .where('taskOwner', isEqualTo: taskOwner)
  //         .where('contact', isEqualTo: contact)
  //         .where('fromDate', isEqualTo: fromDate)
  //         .where('dueDate', isEqualTo: dueDate)
  //         .get();
  //
  //     if (querySnapshot.docs.isNotEmpty) {
  //       showCustomToast(context, 'Task with the same details and date already exists.');
  //       return;
  //     }
  //
  //     await FirebaseFirestore.instance.collection('tasks').add({
  //       'taskName': taskName,
  //       'taskOwner': taskOwner,
  //       'contact': contact,
  //       'fromDate': fromDate,
  //       'dueDate': dueDate,
  //       'priority': priority ?? 'Medium',
  //       'status': status ?? 'Not Started',
  //       'assignedEmployeeId': selectedEmployeeIds, // Save the assigned employee ID
  //       'uid': user.uid,
  //       'createdAt': FieldValue.serverTimestamp(),
  //     });
  //
  //     showCustomToast(context, 'Task added successfully!');
  //     // Clear all fields
  //     taskNameController.clear();
  //     ownerNameController.clear();
  //     contactController.clear();
  //     fromDateController.clear();
  //     dueDateController.clear();
  //     setState(() {
  //       priority = null;
  //       status = null;
  //       selectedEmployeeIds = null;
  //     });
  //
  //     Navigator.pop(context);
  //   } catch (e) {
  //     showCustomToast(context, 'Failed to save task: $e');
  //   }
  // }



  List<QueryDocumentSnapshot> _sortTasks(List<QueryDocumentSnapshot> tasks) {
    DateTime now = DateTime.now();

    tasks.sort((b, a) {
      DateTime aDueDate = DateTime.parse(a['dueDate']);
      DateTime bDueDate = DateTime.parse(b['dueDate']);

      // Send outdated tasks to the end
      bool aOutdated = aDueDate.isBefore(now);
      bool bOutdated = bDueDate.isBefore(now);
      if (aOutdated && !bOutdated) return 1;
      if (!aOutdated && bOutdated) return -1;

      // Sort by date
      int dateComparison = aDueDate.compareTo(bDueDate);
      if (dateComparison != 0) return dateComparison;

      // Sort by priority
      Map<String, int> priorityMap = {'High': 3, 'Medium': 2, 'Low': 1};
      int aPriority = priorityMap[a['priority']] ?? 3;
      int bPriority = priorityMap[b['priority']] ?? 3;
      return aPriority.compareTo(bPriority);
    });

    return tasks;
  }

  Widget _buildAddTaskBottomSheet(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Task',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B)),
            ),
            const SizedBox(height: 16),
            CustomTextField(label: 'Task Name', controller: taskNameController,
              focusNode: taskNameFocusNode,
              onFieldSubmitted: () => requestFocus(ownerNameFocusNode, context),
            ),
            const SizedBox(height: 16),
            CustomTextField(label: 'Task Owner', controller: ownerNameController,
              focusNode: ownerNameFocusNode,
              onFieldSubmitted: () => requestFocus(contactFocusNode, context),),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Contact',
              controller: contactController,
              focusNode: contactFocusNode,
              // onFieldSubmitted: () => requestFocus(fromDateFocusNode, context),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 16),
            CustomDatePickerField(label: 'Initial Date', controller: fromDateController,),
            const SizedBox(height: 16),
            CustomDatePickerField(label: 'Deadline', controller: dueDateController),
            const SizedBox(height: 16),
            CustomDropdownField(
              label: 'Priority',
              items: const ['High', 'Medium', 'Low'],
              onChanged: (value) => priority = value,
            ),
            const SizedBox(height: 16),
            CustomDropdownField(
              label: 'Status',
              items: const ['Not Started', 'In Progress', 'Completed'],
              onChanged: (value) => status = value,
            ),
            const SizedBox(height: 16),
            // Dropdown for selecting an employee
            // const SizedBox(height: 16),
            if (employees.isNotEmpty && (FirebaseAuth.instance.currentUser?.email == 'info@technosofts.net'))
              MultiSelectDialogField<String>(
                backgroundColor: Colors.white,
                searchHint: 'Employees',
                buttonText: const Text('Employees',style: TextStyle(color: Colors.grey),),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.grey)
                ),
                items: employees
                    .map((employee) => MultiSelectItem<String>(
                  employee['id']!,
                  employee['name'] ?? 'N/A',
                ))
                    .toList(),
                title: const Text("Assign to Employees"),
                onConfirm: (values) {
                  setState(() {
                    selectedEmployeeIds = List<String>.from(values);
                  });
                },
                chipDisplay: MultiSelectChipDisplay<String>(
                  onTap: (value) {
                    setState(() {
                      selectedEmployeeIds?.remove(value);
                    });
                  },
                ),
              )
            else
              const SizedBox.shrink(),
            const SizedBox(height: 20),
        
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[400],
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: saveTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B263B),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save Task'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        return const Center(
          child: Text('User not authenticated.'),
        );
      }

      return FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users') // Assuming the role is stored here
            .doc(_employeeId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CustomLoadingIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Error loading user role.'));
          }

          var userDoc = snapshot.data;
          var role = userDoc?.get('role');

          if (role == null) {
            return const Center(child: Text('Role not found.'));
          }

          // If the user is an admin, show all tasks. If employee, show only assigned tasks.
          return Scaffold(
            backgroundColor: Colors.white,
            body: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        alignment: Alignment.center,
                        child: SizedBox(
                          height: 60,
                          child: Stack(
                            children: [
                              CustomSearchBarWidget(
                                onSearch: (query) {
                                  setState(() {
                                    _searchQuery = query;
                                  });
                                },
                              ),
                              Positioned(
                                right: 8,
                                top: 0,
                                bottom: 0,
                                child: IconButton(
                                  icon: const Icon(FontAwesomeIcons.slidersH, color: Color(0xFF1B263B)),
                                  onPressed: () => _showFilterDialog(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream:role == 'admin'
                        ? FirebaseFirestore.instance
                        .collection('tasks')// Admin can see all tasks
                        .orderBy('createdAt', descending: true)
                        .snapshots()
                        : FirebaseFirestore.instance
                        .collection('employees')
                        .doc(_employeeId)
                        .collection('tasks').orderBy('createdAt', descending: true) // Fetch tasks for the current employee
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CustomLoadingIndicator());
                      }

                      if (snapshot.hasError) {
                        return const Center(child: Text('An error occurred.'));
                      }

                      // Log the current user UID for debugging
                      print('Current User UID: $_employeeId');

                      var tasks = snapshot.data?.docs ?? [];

                      // Debugging: Print all task data
                      for (var task in tasks) {
                        print('Task Data: ${task.data()}');
                      }

                      final filteredTasks = tasks.where((doc) {
                        final taskName = doc['taskName'] ?? '';
                        final dueDate = doc['dueDate'] ?? '';
                        final matchesTaskName = taskName.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                        final matchesDueDate = dueDate.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                        final matchesPriority = priority == null || (doc['priority'] ?? 'Medium') == priority;
                        final matchesStatus = status == null || (doc['status'] ?? 'Not Started') == status;
                        return matchesTaskName && matchesDueDate && matchesPriority && matchesStatus;
                      }).toList();

                      tasks = _sortTasks(filteredTasks);

                      if (tasks.isEmpty) {
                        return const Center(
                          child: Text(
                            'No tasks available. \nClick + to add a task.',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          final taskName = task['taskName'] ?? 'N/A';
                          final status = task['status'] ?? 'N/A';
                          final priority = task['priority'] ?? 'N/A';
                          final dueDate = task['dueDate'] ?? 'N/A';

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TaskDetailsPage(
                                    taskId: task.id,
                                  ),
                                ),
                              );
                            },
                            child: CustomCardForDetail(
                              Title: taskName,
                              Label1: 'Status',
                              Label1value: status,
                              Label2: 'Priority',
                              Label2value: priority,
                              Label3: 'Deadline',
                              Label3value: dueDate,
                              showDropdown: true,
                              dropdownItems: const ['Not Started', 'In Progress', 'Completed'],
                              onDropdownItemSelected: (newStatus) {
                                if (newStatus != status) {
                                  _updateTaskStatus(task.id, newStatus);
                                }
                              },
                              onDelete: () {
                              role == 'admin' ?  showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text('Confirm Deletion'),
                                      content: const Text('Are you sure you want to delete this task?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop(); // Close the dialog
                                          },
                                          child: const Text('Cancel', style: TextStyle(color: Colors.black)),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            try {
                                              // Delete the account document from Firestore
                                              await FirebaseFirestore.instance
                                                  .collection('tasks')
                                                  .doc(task.id) // Use the account document ID
                                                  .delete();

                                              // Show success message
                                              showCustomToast(context, 'Task deleted successfully!');

                                            } catch (e) {
                                              // Handle any errors
                                              showCustomToast(context, 'Failed to delete task: $e');

                                            }

                                            Navigator.of(context).pop(); // Close the dialog
                                          },
                                          child: const Text('Delete' , style: TextStyle(color: Colors.red),),
                                        ),
                                      ],
                                    );
                                  },
                                ): showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: const Text('Alert'),
                                    content: const Text('You dont have permission to delete this task?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop(); // Close the dialog
                                        },
                                        child: const Text('Cancel', style: TextStyle(color: Colors.black)),
                                      ),

                                    ],
                                  );
                                },
                              );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) {
                    return _buildAddTaskBottomSheet(context);
                  },
                );
              },
              backgroundColor: Colors.white,
              child: const FaIcon(FontAwesomeIcons.plus, color: Color(0xFF1B263B)),
            ),
          );
        },
      );
    } catch (e) {
      return Center(
        child: Text('An unexpected error occurred: $e'),
      );
    }
  }


  void _showFilterDialog(BuildContext context) {
    String? selectedStatus = status; // Track the selected status locally
    String? selectedPriority = priority; // Track the selected priority locally

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Filter Options',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // All option
                    Center(
                      child: _buildFilterButton(
                        label: 'All',
                        isSelected: selectedStatus == null && selectedPriority == null,
                        onTap: () {
                          setState(() {
                            selectedStatus = null;
                            selectedPriority = null;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status Heading and Options
                    const Text(
                      'Status',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    Wrap(
                      spacing: 16.0, // Space between items horizontally.
                      runSpacing: 8.0, // Space between rows vertically.
                      alignment: WrapAlignment.center,
                      children: [
                        _buildFilterButton(
                          label: 'Not Started',
                          isSelected: selectedStatus == 'Not Started',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Not Started';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'In Progress',
                          isSelected: selectedStatus == 'In Progress',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'In Progress';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Completed',
                          isSelected: selectedStatus == 'Completed',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Completed';
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Priority Heading and Options
                    const Text(
                      'Priority',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    Wrap(
                      spacing: 16.0, // Space between items horizontally.
                      runSpacing: 8.0, // Space between rows vertically.
                      alignment: WrapAlignment.center,
                      children: [
                        _buildFilterButton(
                          label: 'High',
                          isSelected: selectedPriority == 'High',
                          onTap: () {
                            setState(() {
                              selectedPriority = 'High';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Medium',
                          isSelected: selectedPriority == 'Medium',
                          onTap: () {
                            setState(() {
                              selectedPriority = 'Medium';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Low',
                          isSelected: selectedPriority == 'Low',
                          onTap: () {
                            setState(() {
                              selectedPriority = 'Low';
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                  ],
                ),
              );
            },
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  status = selectedStatus;
                  priority = selectedPriority;
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B263B),
                foregroundColor: Colors.white,
              ),
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepOrange : Colors.grey,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
