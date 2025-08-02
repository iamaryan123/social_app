import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomCards/other_lists_card.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/search_bar.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/OtherScreens/DealsScreen/deals_details.dart';

class DealsScreen extends StatefulWidget {
  const DealsScreen({super.key});

  @override
  State<DealsScreen> createState() => _DealsScreenState();
}

class _DealsScreenState extends State<DealsScreen> {
  final dealNameController = TextEditingController();
  final dealValueController = TextEditingController();
  final closeDateController = TextEditingController();
  final associatedContactController = TextEditingController();
  final assignedToController = TextEditingController();
  String? stage;
  String? priority;
  String? status;

  // Search query state
  String _searchQuery = '';

  @override
  void dispose() {
    dealNameController.dispose();
    dealValueController.dispose();
    closeDateController.dispose();
    associatedContactController.dispose();
    assignedToController.dispose();
    super.dispose();
  }

  Future<void> _updateDealStatus(String dealId, String newStatus) async {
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
      await FirebaseFirestore.instance.collection('deals').doc(dealId).update({
        'status': newStatus,
      });

      // Wait a moment to ensure the loading dialog is displayed before dismissing it
      await Future.delayed(const Duration(milliseconds: 500));

      // Dismiss loading indicator
      Navigator.pop(context);

      // Show success message
      showCustomToast(context, 'Deals status updated successfully!');
    } catch (e) {
      // Dismiss loading indicator
      Navigator.pop(context);

      // Show error message
      showCustomToast(context, 'Failed to update deal status: $e');
    }
  }

  Future<void> saveDeal() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final dealName = dealNameController.text.trim();
      final dealValue = dealValueController.text.trim();
      final closeDate = closeDateController.text.trim();
      final associatedContact = associatedContactController.text.trim();
      final assignedTo = assignedToController.text.trim();

      if (dealName.isEmpty || dealValue.isEmpty || closeDate.isEmpty) {
        showCustomToast(context, 'Please fill all the required fields');
        return;
      }

      // Check for duplicate tasks
      final querySnapshot = await FirebaseFirestore.instance
          .collection('deals')
          .where('uid', isEqualTo: user.uid)
          .where('dealName', isEqualTo: dealName)
          .where('dealValue', isEqualTo: dealValue)
          .where('closeDate', isEqualTo: closeDate)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        showCustomToast(context, 'Deal with the same details already exists.');

        return;
      }

      await FirebaseFirestore.instance.collection('deals').add({
        'dealName': dealName,
        'dealValue': dealValue,
        'stage': stage ?? 'Prospecting',
        'priority': priority ?? 'Medium',
        'status': status ?? 'Open',
        'closeDate': closeDate,
        'associatedContact': associatedContact.isEmpty ? null : associatedContact,
        'assignedTo': assignedTo.isEmpty ? null : assignedTo,
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      showCustomToast(context, 'Deal added successfully!');

      // Clear all fields
      dealNameController.clear();
      dealValueController.clear();
      closeDateController.clear();
      associatedContactController.clear();
      assignedToController.clear();
      setState(() {
        priority = null;
        status = null;
      });

      Navigator.pop(context);
    } catch (e) {
      showCustomToast(context, 'Failed to save deal: $e');

    }
  }

  Widget _buildAddDealBottomSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add New Deal',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B)),
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Deal Name', controller: dealNameController),
          const SizedBox(height: 16),
          CustomTextField(label: 'Deal Value', controller: dealValueController),
          const SizedBox(height: 16),
          CustomDatePickerField(
            label: 'Close Date',
            controller: closeDateController,
          ),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Stage',
            items: const ['Prospecting', 'Negotiation', 'Closed-Won', 'Closed-Lost'],
            onChanged: (value) => stage = value,
          ),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Priority',
            items: const ['High', 'Medium', 'Low'],
            onChanged: (value) => priority = value,
          ),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Status',
            items: const ['Open', 'In Progress', 'Completed'],
            onChanged: (value) => status = value,
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Associated Contact (Optional)', controller: associatedContactController),
          const SizedBox(height: 16),
          CustomTextField(label: 'Assigned To (Optional)', controller: assignedToController),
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
                onPressed: saveDeal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B263B),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Deal'),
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
        title: const Text('Deals',
          style: TextStyle(color: Colors.white , fontWeight: FontWeight.bold),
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
                  .collection('deals')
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

                var deals = snapshot.data?.docs ?? [];

                if (deals.isEmpty) {
                  return const Center(
                    child: Text(
                      ' No deals available. \nClick + to add a deal.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                final filteredDeals = deals.where((doc) {
                  final dealName = doc['dealName'] ?? '';
                  final matchesDealName = dealName.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                  final matchesPriority = priority == null ||
                      (doc['priority'] ?? 'Medium') == priority;
                  final matchesStatus =
                      status == null || (doc['status'] ?? 'Open') == status;
                  final matchesStage =
                      stage == null || (doc['stage'] ?? 'Negotiation') == stage;
                  return matchesDealName && matchesPriority && matchesStatus && matchesStage;
                }).toList();

                if (filteredDeals.isEmpty) {
                  return const Center(
                    child: Text(
                      'No deals match your search query.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                // Sort filteredDeals based on the closeDate
                filteredDeals.sort((a, b) {
                  final closeDateA = DateTime.parse(a['closeDate']);
                  final closeDateB = DateTime.parse(b['closeDate']);
                  return closeDateA.compareTo(closeDateB);
                });

                return ListView.builder(
                  itemCount: filteredDeals.length,
                  itemBuilder: (context, index) {
                    final deal = filteredDeals[index];
                    final dealName = deal['dealName'] ?? 'N/A';
                    final stage = deal['stage'] ?? 'N/A';
                    final dealValue = deal['dealValue'] ?? 'N/A';
                    final closeDate = deal['closeDate'] ?? 'N/A';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DealsDetailsPage(
                              dealId : deal.id,
                            ),
                          ),
                        );
                      },
                      child: CustomCardForDetail(
                        Title: dealName,
                        Label1: 'Deal Value',
                        Label1value: dealValue,
                        Label2: 'Stage',
                        Label2value: stage,
                        Label3: 'Closed Date',
                        Label3value: closeDate,
                        showDropdown: true,
                        dropdownItems: const ['Open', 'In Progress', 'Completed'],
                        onDropdownItemSelected: (newStatus) {
                          if (newStatus != status) {
                            _updateDealStatus(deal.id, newStatus);
                          }
                        },
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Confirm Deletion'),
                                content: const Text('Are you sure you want to delete this deal?'),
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
                                            .collection('deals')
                                            .doc(deal.id) // Use the account document ID
                                            .delete();

                                        // Show success message
                                        showCustomToast(context, 'Deal deleted successfully!');

                                      } catch (e) {
                                        // Handle any errors
                                        showCustomToast(context, 'Failed to delete deal: $e');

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
              return _buildAddDealBottomSheet(context);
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
    String? selectedStage = stage; // Track the selected call type locally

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
                        isSelected: selectedStatus == null && selectedPriority == null && selectedStage == null,
                        onTap: () {
                          setState(() {
                            selectedStatus = null;
                            selectedPriority = null;
                            selectedStage = null;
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
                          label: 'Open',
                          isSelected: selectedStatus == 'Open',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Open';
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
                      'Stage',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    Wrap(
                      spacing: 16.0, // Space between items horizontally.
                      runSpacing: 8.0, // Space between rows vertically.
                      alignment: WrapAlignment.center,
                      children: [
                        _buildFilterButton(
                          label: 'Prospecting',
                          isSelected: selectedStage == 'Prospecting',
                          onTap: () {
                            setState(() {
                              selectedStage = 'Prospecting';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Negotiation',
                          isSelected: selectedStage == 'Negotiation',
                          onTap: () {
                            setState(() {
                              selectedStage = 'Negotiation';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Closed-Won',
                          isSelected: selectedStage == 'Closed-Won',
                          onTap: () {
                            setState(() {
                              selectedStage = 'Closed-Won';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'Closed-Lost',
                          isSelected: selectedStage == 'Closed-Lost',
                          onTap: () {
                            setState(() {
                              selectedStage = 'Closed-Lost';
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
                  stage = selectedStage;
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