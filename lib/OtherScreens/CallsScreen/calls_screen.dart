import 'dart:async';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomCards/other_lists_card.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/search_bar.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/OtherScreens/CallsScreen/calls_details.dart';
import 'package:social_app/Utils/utils.dart';

class CallsScreen extends StatefulWidget {
  const CallsScreen({super.key});

  @override
  State<CallsScreen> createState() => _CallsScreenState();
}

class _CallsScreenState extends State<CallsScreen> {

  String _searchQuery = '';

  final callTitleController = TextEditingController();
  final participantController = TextEditingController();
  final timeController = TextEditingController();
  final dateController = TextEditingController();
  final FocusNode callTitleFocusNode = FocusNode();
  final FocusNode participantFocusNode = FocusNode();
  final FocusNode timerFocusNode = FocusNode();
  final FocusNode dateFocusNode = FocusNode();
  
  String? priority;
  String? status;
  String? callType;


  @override
  void dispose() {
    callTitleController.dispose();
    participantController.dispose();
    timeController.dispose();
    dateController.dispose();
    callTitleFocusNode.dispose();
    participantFocusNode.dispose();
    timerFocusNode.dispose();
    dateFocusNode.dispose();
    super.dispose();
  }

  Future<void> _updateCallStatus(String callId, String newStatus) async {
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
      await FirebaseFirestore.instance.collection('calls').doc(callId).update({
        'status': newStatus,
      });

      // Wait a moment to ensure the loading dialog is displayed before dismissing it
      await Future.delayed(const Duration(milliseconds: 500));
      // Dismiss loading indicator
      Navigator.pop(context);

      // Show success message
      showCustomToast(context, 'Call status updated successfully!');
    } catch (e) {
      // Dismiss loading indicator
      Navigator.pop(context);

      // Show error message
      showCustomToast(context, 'Failed to update call status: $e');
    }
  }

  Future<void> saveCall() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final callTitle = callTitleController.text.trim();
      final participant = participantController.text.trim();
      final time = timeController.text.trim();
      final date = dateController.text.trim();

      if (callTitle.isEmpty || participant.isEmpty || time.isEmpty || date.isEmpty) {
        showCustomToast(context, 'Please fill all the required fields');

        return;
      }

      // Check for duplicate tasks
      final querySnapshot = await FirebaseFirestore.instance
          .collection('calls')
          .where('uid', isEqualTo: user.uid)
          .where('callTitle', isEqualTo: callTitle)
          .where('date', isEqualTo: date)
          .where('time', isEqualTo: time)
          .where('participant', isEqualTo: participant)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        showCustomToast(context, 'Call with the same details and date already exists.');

        return;
      }

      await FirebaseFirestore.instance.collection('calls').add({
        'callTitle': callTitle,
        'date': date,
        'time': time,
        'participant': participant,
        'priority': priority ?? 'Medium',
        'status': status ?? 'Scheduled',
        'callType': callType ?? 'Audio',
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      showCustomToast(context, 'Call added successfully!');

      // Clear all fields
      callTitleController.clear();
      participantController.clear();
      timeController.clear();
      dateController.clear();
      setState(() {
        priority = null;
        status = null;
        callType = null;
      });

      Navigator.pop(context);
    } catch (e) {
      showCustomToast(context, 'Failed to save call: $e');

    }
  }

  Widget _buildAddCallBottomSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add New Call',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B)),
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Call Title', controller: callTitleController,focusNode: callTitleFocusNode,onFieldSubmitted: ()=> requestFocus(participantFocusNode, context),),
          const SizedBox(height: 16),
          CustomTextField(label: 'Participant', controller: participantController,focusNode: participantFocusNode,),
          const SizedBox(height: 16),
          CustomTimePickerField(label: 'Time', controller: timeController),
          const SizedBox(height: 16),
          CustomDatePickerField(label: 'Date', controller: dateController),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Priority',
            items: const ['High', 'Medium', 'Low'],
            onChanged: (value) => priority = value,
          ),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Status',
            items: const ['Scheduled', 'In Progress', 'Completed'],
            onChanged: (value) => status = value,
          ),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Call Type',
            items: const ['Audio', 'Video', 'Conference'],
            onChanged: (value) => callType = value,
          ),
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
                onPressed: saveCall,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B263B),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Call'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Center(
        child: Text('User not authenticated.'),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calls',
          style: const TextStyle(color: Colors.white , fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B263B),
        automaticallyImplyLeading: false, // Hides the back icon
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  alignment: Alignment.center, // Align the search bar to the center.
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
                          right: 8, // Align the icon button to the right-center.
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
              stream: FirebaseFirestore.instance
                  .collection('calls')
                  .where('uid', isEqualTo: currentUser.uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CustomLoadingIndicator(
                  ));
                }

                if (snapshot.hasError) {
                  return const Center(child: Text('An error occurred.'));
                }

                var calls = snapshot.data?.docs ?? [];

                // Apply the search filter
                  final filteredCalls = calls.where((doc) {
                    final callTitle = doc['callTitle'] ?? '';
                    final participant = doc['participant'] ?? '';
                    final matchesCallTitle = callTitle.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                    final matchesParticipant = participant.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                    final matchesPriority = priority == null ||
                        (doc['priority'] ?? 'Medium') == priority;
                    final matchesStatus =
                        status == null || (doc['status'] ?? 'Scheduled') == status;
                    final matchesCallType =
                        callType == null || (doc['callType'] ?? 'Audio') == callType;
                    return matchesCallTitle && matchesParticipant && matchesPriority && matchesStatus && matchesCallType;
                  }).toList();

                if (filteredCalls.isEmpty) {
                  return const Center(
                    child: Text(
                      ' No calls available. \nClick + to add a call.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                filteredCalls.sort((a, b) {
                  // Parse date and compare
                  DateTime dateA = DateTime.parse(a['date']);
                  DateTime dateB = DateTime.parse(b['date']);
                  int dateComparison = dateA.compareTo(dateB);

                  if (dateComparison != 0) return dateComparison;

                  // If dates are the same, compare times
                  TimeOfDay timeA = TimeOfDay(hour: int.parse(a['time'].split(':')[0]), minute: int.parse(a['time'].split(':')[1]));
                  TimeOfDay timeB = TimeOfDay(hour: int.parse(b['time'].split(':')[0]), minute: int.parse(b['time'].split(':')[1]));

                  // Convert TimeOfDay to DateTime for comparison
                  DateTime dateTimeA = DateTime(0, 0, 0, timeA.hour, timeA.minute); // Arbitrary date (00/00/0000)
                  DateTime dateTimeB = DateTime(0, 0, 0, timeB.hour, timeB.minute); // Arbitrary date (00/00/0000)

                  int timeComparison = dateTimeA.compareTo(dateTimeB);

                  if (timeComparison != 0) return timeComparison;

                  // If time is the same, compare priority
                  List<String> priorities = ['High', 'Medium', 'Low'];
                  int priorityA = priorities.indexOf(a['priority']);
                  int priorityB = priorities.indexOf(b['priority']);
                  return priorityA.compareTo(priorityB);
                });

                return ListView.builder(
                  itemCount: filteredCalls.length,
                  itemBuilder: (context, index) {
                    final call = calls[index];
                    final callTitle = call['callTitle'] ?? 'N/A';
                    final date = call['date'] ?? 'N/A';
                    final time = call['time'] ?? 'N/A';
                    final participant = call['participant'] ?? 'N/A';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CallsDetailsPage(
                              callId : call.id,
                            ),
                          ),
                        );
                      },
                      child: CustomCardForDetail(
                        Title: callTitle,
                        Label1: 'Date',
                        Label1value: date,
                        Label2: 'Time',
                        Label2value: time,
                        Label3: 'Participant',
                        Label3value: participant,
                        showDropdown: true,
                        dropdownItems: const ['Scheduled', 'In Progress', 'Completed'],
                        onDropdownItemSelected: (newStatus) {
                          if (newStatus != status) {
                            _updateCallStatus(call.id, newStatus);
                          }
                        },
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Confirm Deletion'),
                                content: const Text('Are you sure you want to delete this call schedule?'),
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
                                            .collection('calls')
                                            .doc(call.id) // Use the account document ID
                                            .delete();

                                        // Show success message
                                        showCustomToast(context, 'Call data deleted successfully!');

                                      } catch (e) {
                                        // Handle any errors
                                        showCustomToast(context, 'Failed to delete call data: $e');

                                      }

                                      Navigator.of(context).pop(); // Close the dialog
                                    },
                                    child: const Text('Delete' , style: TextStyle(color: Colors.red),),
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
              return _buildAddCallBottomSheet(context);
            },
          );
        },
        backgroundColor: Colors.white,
        child: const FaIcon(FontAwesomeIcons.plus, color: Color(0xFF1B263B)),
      ),
      bottomNavigationBar: const SizedBox(height: 30), // SizedBox added after the FloatingActionButton
    );
  }

  void _showFilterDialog(BuildContext context) {
    String? selectedStatus = status; // Track the selected status locally
    String? selectedPriority = priority; // Track the selected priority locally
    String? selectedCallType = callType; // Track the selected call type locally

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
                        isSelected: selectedStatus == null && selectedPriority == null && selectedCallType == null,
                        onTap: () {
                          setState(() {
                            selectedStatus = null;
                            selectedPriority = null;
                            selectedCallType = null;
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
                          label: 'Scheduled',
                          isSelected: selectedStatus == 'Scheduled',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Scheduled';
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

                    // Priority Heading and Options
                    const Text(
                      'Call Type',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    Wrap(
                      spacing: 16.0, // Space between items horizontally.
                      runSpacing: 8.0, // Space between rows vertically.
                      alignment: WrapAlignment.center,
                      children: [
                        _buildFilterButton(
                          label: 'Conference',
                          isSelected: selectedCallType == 'Conference',
                          onTap: () {
                            setState(() {
                              selectedCallType = 'Conference';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Audio',
                          isSelected: selectedCallType == 'Audio',
                          onTap: () {
                            setState(() {
                              selectedCallType = 'Audio';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Video',
                          isSelected: selectedCallType == 'Video',
                          onTap: () {
                            setState(() {
                              selectedCallType = 'Video';
                            });
                          },
                        ),
                      ],
                    ),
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
                  callType = selectedCallType;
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