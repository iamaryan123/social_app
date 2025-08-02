import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomCards/other_lists_card.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/search_bar.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/OtherScreens/LeadsScreen/leads_details.dart';
import 'package:social_app/Utils/utils.dart';

class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  String _searchQuery = ''; // For storing the search input

  final leadNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final leadSourceController = TextEditingController();
  final locationController = TextEditingController();
  final leadNameFocusNode = FocusNode();
  final phoneFocusNode = FocusNode();
  final emailFocusNode = FocusNode();
  final leadSourceFocusNode = FocusNode();
  final locationFocusNode = FocusNode();
  String? status;

  @override
  void dispose() {
    leadNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    leadSourceController.dispose();
    locationController.dispose();
    locationFocusNode.dispose();
    phoneFocusNode.dispose();
    emailFocusNode.dispose();
    leadSourceFocusNode.dispose();
    leadNameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _updateLeadStatus(String leadId, String newStatus) async {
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
      await FirebaseFirestore.instance.collection('leads').doc(leadId).update({
        'status': newStatus,
      });

      // Wait a moment to ensure the loading dialog is displayed before dismissing it
      await Future.delayed(const Duration(milliseconds: 500));
      // Dismiss loading indicator
      Navigator.pop(context);
      // Show success message
      showCustomToast(context, 'Leads status updated successfully!');
    } catch (e) {
      // Dismiss loading indicator
      Navigator.pop(context);

      // Show error message
      showCustomToast(context, 'Failed to update leads status: $e');
    }
  }

  Future<void> saveLead() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final leadName = leadNameController.text.trim();
      final phone = phoneController.text.trim();
      final email = emailController.text.trim();
      final leadSource = leadSourceController.text.trim();
      final location = locationController.text.trim();

      if (leadName.isEmpty || phone.isEmpty || leadSource.isEmpty || location.isEmpty) {
        showCustomToast(context, 'Please fill all the required fields');

        return;
      }

      // Check for duplicate tasks
      final querySnapshot = await FirebaseFirestore.instance
          .collection('leads')
          .where('uid', isEqualTo: user.uid)
          .where('leadName', isEqualTo: leadName)
          .where('phone', isEqualTo: phone)
          .where('leadSource', isEqualTo: leadSource)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        showCustomToast(context, 'Lead with the same details already exists.');

        return;
      }

      await FirebaseFirestore.instance.collection('leads').add({
        'leadName': leadName,
        'phone': phone,
        'email': email.isNotEmpty ? email : null,
        'leadSource': leadSource,
        'location': location,
        'status': status ?? 'New',
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      showCustomToast(context, 'Lead added successfully!');

      // Clear all fields
      leadNameController.clear();
      phoneController.clear();
      emailController.clear();
      leadSourceController.clear();
      locationController.clear();
      setState(() {
        status = null;
      });

      Navigator.pop(context);
    } catch (e) {
      showCustomToast(context, 'Failed to save lead: $e');

    }
  }

  Widget _buildAddLeadBottomSheet(BuildContext context) {


    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              label: 'Lead Name',
              controller: leadNameController,
              focusNode: leadNameFocusNode,
              onFieldSubmitted: () => requestFocus(phoneFocusNode, context),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Phone',
              controller: phoneController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              focusNode: phoneFocusNode,
              onFieldSubmitted: () => requestFocus(emailFocusNode, context)
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Email (Optional)',
              controller: emailController,
              focusNode: emailFocusNode,
              onFieldSubmitted: () => requestFocus(leadSourceFocusNode, context)
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Lead Source',
              controller: leadSourceController,
              focusNode: leadSourceFocusNode,
              onFieldSubmitted: () => requestFocus(locationFocusNode, context)
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Location',
              controller: locationController,
              focusNode: locationFocusNode,
              // onFieldSubmitted: () => requestFocus(FocusScope.of(context)., context)
            ),
            const SizedBox(height: 16),
            CustomDropdownField(
              label: 'Status',
              items: const ['New', 'Contacted', 'Qualified', 'Lost'],
              onChanged: (value) => status = value,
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
                  onPressed: saveLead,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B263B),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save Lead'),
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
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Center(
        child: Text('User not authenticated.'),
      );
    }

    return Scaffold(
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
                  .collection('leads')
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

                var leads = snapshot.data?.docs ?? [];

                // Apply search filter
                  final filteredLeads = leads.where((doc) {
                    final leadName = doc['leadName'] ?? '';
                    final location = doc['location'] ?? '';
                    final matchesLeadName = leadName.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                    final matchesLocation = location.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                    final matchesStatus =
                        status == null || (doc['status'] ?? 'New') == status;
                    return matchesLeadName && matchesLocation&& matchesStatus;
                  }).toList();

                if (filteredLeads.isEmpty) {
                  return const Center(
                    child: Text(
                      ' No leads available. \nClick + to add a lead.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredLeads.length,
                  itemBuilder: (context, index) {
                    final lead = leads[index];
                    final leadName = lead['leadName'] ?? 'N/A';
                    final leadSource = lead['leadSource'] ?? 'N/A';
                    final location = lead['location'] ?? 'N/A';
                    final createdAt = (lead['createdAt'] as Timestamp?)?.toDate().toLocal().toString().split(' ')[0] ?? 'N/A';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LeadsDetailsPage(
                              leadId: lead.id,
                            ),
                          ),
                        );
                      },

                      child: CustomCardForDetail(
                        Title: leadName,
                        Label1: 'Lead Source',
                        Label1value: leadSource,
                        Label2: 'Location',
                        Label2value: location,
                        Label3: 'Added On',
                        Label3value: createdAt,
                        showDropdown: true,
                        dropdownItems: const ['New', 'Contacted', 'Qualified' , 'Lost'],
                        onDropdownItemSelected: (newStatus) {
                          if (newStatus != status) {
                            _updateLeadStatus(lead.id, newStatus);
                          }
                        },
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Confirm Deletion'),
                                content: const Text('Are you sure you want to delete this lead?'),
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
                                            .collection('leads')
                                            .doc(lead.id) // Use the account document ID
                                            .delete();

                                        // Show success message
                                        showCustomToast(context, 'Lead deleted successfully!');

                                      } catch (e) {
                                        // Handle any errors
                                        showCustomToast(context, 'Failed to delete lead: $e');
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
              return Column(
                mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Padding(
                  padding: EdgeInsets.only(left: 16.0,top: 10.0),
                  child: Text(
                    'Add New Lead',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B)),
                  ),
                ),
                const SizedBox(height: 16),
                _buildAddLeadBottomSheet(context)]);
            },
          );
        },
        backgroundColor: Colors.white,
        child: const FaIcon(FontAwesomeIcons.plus, color: Color(0xFF1B263B)),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    String? selectedStatus = status; // Track the selected status locally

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
                        isSelected: selectedStatus == null,
                        onTap: () {
                          setState(() {
                            selectedStatus = null;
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
                          label: 'New',
                          isSelected: selectedStatus == 'New',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'New';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Contacted',
                          isSelected: selectedStatus == 'Contacted',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Contacted';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Qualified',
                          isSelected: selectedStatus == 'Qualified',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Qualified';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Lost',
                          isSelected: selectedStatus == 'Lost',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Lost';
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
