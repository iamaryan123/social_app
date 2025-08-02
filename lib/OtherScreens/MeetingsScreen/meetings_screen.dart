import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomCards/other_lists_card.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/search_bar.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/OtherScreens/MeetingsScreen/meetings_details.dart';
import 'package:social_app/Utils/utils.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  final TextEditingController meetingTitleController = TextEditingController();
   final FocusNode meetingTitleFocusNode = FocusNode();
  final FocusNode participantFocusNode = FocusNode();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController agendaController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();

  String _searchQuery = '';
  String? priority;
  String? status;

  @override
  void dispose() {
    meetingTitleController.dispose();
    locationController.dispose();
    timeController.dispose();
    agendaController.dispose();
    dueDateController.dispose();
    meetingTitleFocusNode.dispose();
    participantFocusNode.dispose();
    super.dispose();
  }

  Future<void> _updateMeetingStatus(String meetingId, String newStatus) async {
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
      await FirebaseFirestore.instance.collection('meetings').doc(meetingId).update({
        'status': newStatus,
      });

      // Wait a moment to ensure the loading dialog is displayed before dismissing it
      await Future.delayed(const Duration(milliseconds: 500));

      // Dismiss loading indicator
      Navigator.pop(context);

      // Show success message
      showCustomToast(context, 'Meeting status updated successfully!');
    } catch (e) {
      // Dismiss loading indicator
      Navigator.pop(context);

      // Show error message
      showCustomToast(context, 'Failed to update meeting status: $e');
    }
  }

  Future<void> saveMeeting() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final meetingTitle = meetingTitleController.text.trim();
      final location = locationController.text.trim();
      final time = timeController.text.trim();
      final agenda = agendaController.text.trim();
      final date = dueDateController.text.trim();

      if (meetingTitle.isEmpty || location.isEmpty || time.isEmpty || date.isEmpty) {
        showCustomToast(context, 'Please fill all the required fields');

        return;
      }

      // Check for duplicate tasks
      final querySnapshot = await FirebaseFirestore.instance
          .collection('meetings')
          .where('uid', isEqualTo: user.uid)
          .where('meetingTitle', isEqualTo: meetingTitle)
          .where('date', isEqualTo: date)
          .where('time', isEqualTo: time)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        showCustomToast(context, 'Meeting with the same details and date already exists.');

        return;
      }

      await FirebaseFirestore.instance.collection('meetings').add({
        'meetingTitle': meetingTitle,
        'date': date,
        'time': time,
        'location': location,
        'agenda': agenda.isEmpty ? null : agenda,
        'priority': priority ?? 'Medium',
        'status': status ?? 'Scheduled',
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      showCustomToast(context, 'Meeting added successfully!');

      // Clear all fields
      meetingTitleController.clear();
      locationController.clear();
      timeController.clear();
      agendaController.clear();
      dueDateController.clear();
      setState(() {
        priority = null;
        status = null;
      });

      Navigator.pop(context);
    } catch (e) {
      showCustomToast(context, 'Failed to save meeting: $e');

    }
  }

  Widget _buildAddMeetingBottomSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        shrinkWrap: true,
        children: [
          const Text(
            'Add New Meeting',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B)),
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Meeting Title', controller: meetingTitleController,focusNode: meetingTitleFocusNode,onFieldSubmitted: ()=> requestFocus(participantFocusNode, context),),
          const SizedBox(height: 16),
          CustomTextField(label: 'Location', controller: locationController,focusNode: participantFocusNode,),
                    const SizedBox(height: 16),

          CustomTextField(label: 'Brief Description (Optional)', controller: agendaController),
          const SizedBox(height: 16),
          CustomTimePickerField(label: 'Time', controller: timeController),
          const SizedBox(height: 16),
          CustomDatePickerField(label: 'Date', controller: dueDateController),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Priority',
            items: const ['High', 'Medium', 'Low'],
            onChanged: (value) => setState(() => priority = value),
          ),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Status',
            items: const ['Scheduled', 'Completed', 'Canceled', 'Rescheduled'],
            onChanged: (value) => setState(() => status = value),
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
                onPressed: saveMeeting,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B263B),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Meeting'),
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
      // appBar: AppBar(
      //   title: const Text(
      //     'Meetings',
      //     style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      //   ),
      //   backgroundColor: const Color(0xFF1B263B),
      //   automaticallyImplyLeading: false, // Hides the back icon
      // ),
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
                  .collection('meetings')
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

                var meetings = snapshot.data?.docs ?? [];

                if (meetings.isEmpty) {
                  return const Center(
                    child: Text(
                      ' No meetings available. \nClick + to add a meeting.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                final filteredMeetings = meetings.where((doc) {
                  final title = doc['meetingTitle'] ?? '';
                  final matchesTitle = title.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                  final matchesPriority = priority == null ||
                      (doc['priority'] ?? 'Medium') == priority;
                  final matchesStatus =
                      status == null || (doc['status'] ?? 'Scheduled') == status;
                  return matchesTitle && matchesPriority && matchesStatus;
                }).toList();

                if (filteredMeetings.isEmpty) {
                  return const Center(
                    child: Text(
                      'No meetings match your search query.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
                // Sorting the meetings based on date, time, and priority
                filteredMeetings.sort((a, b) {
                  // First compare the dates
                  int dateComparison = a['date'].compareTo(b['date']);
                  if (dateComparison != 0) return dateComparison;

                  // If the dates are equal, compare the times
                  int timeComparison = a['time'].compareTo(b['time']);
                  if (timeComparison != 0) return timeComparison;

                  // If the times are equal, compare the priorities (High > Medium > Low)
                  const priorityOrder = {'High': 1, 'Medium': 2, 'Low': 3};
                  int priorityComparison = priorityOrder[a['priority']]!.compareTo(priorityOrder[b['priority']]!);
                  return priorityComparison;
                });

                return ListView.builder(
                  itemCount: filteredMeetings.length,
                  itemBuilder: (context, index) {
                    final meeting = filteredMeetings[index];
                    final meetingTitle = meeting['meetingTitle'] ?? 'N/A';
                    final date = meeting['date'] ?? 'N/A';
                    final time = meeting['time'] ?? 'N/A';
                    final location = meeting['location'] ?? 'N/A';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MeetingsDetailsPage(
                              meetingId : meeting.id,
                            ),
                          ),
                        );
                      },
                      child: CustomCardForDetail(
                        Title: meetingTitle,
                        Label1: 'Date',
                        Label1value: date,
                        Label2: 'Time',
                        Label2value: time,
                        Label3: 'Location',
                        Label3value: location,
                        showDropdown: true,
                        dropdownItems: const ['Scheduled', 'In Progress', 'Completed'],
                        onDropdownItemSelected: (newStatus) {
                          if (newStatus != status) {
                            _updateMeetingStatus(meeting.id, newStatus);
                          }
                        },
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Confirm Deletion'),
                                content: const Text('Are you sure you want to delete this meeting?'),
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
                                            .collection('meetings')
                                            .doc(meeting.id) // Use the account document ID
                                            .delete();

                                        // Show success message
                                        showCustomToast(context, 'Meeting deleted successfully!');

                                      } catch (e) {
                                        // Handle any errors
                                        showCustomToast(context, 'Failed to delete meeting: $e');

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
            builder: (context) => _buildAddMeetingBottomSheet(context),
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
                          label: 'Scheduled',
                          isSelected: selectedStatus == 'Scheduled',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Scheduled';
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
                        _buildFilterButton(
                          label: 'Canceled',
                          isSelected: selectedStatus == 'Canceled',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Canceled';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Rescheduled',
                          isSelected: selectedStatus == 'Rescheduled',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Rescheduled';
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
