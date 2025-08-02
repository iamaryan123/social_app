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
import 'package:social_app/OtherScreens/AccountsScreen/accounts_details.dart';
import 'package:social_app/Utils/utils.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  _AccountsScreenState createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {

  final TextEditingController accountNameController = TextEditingController();
  final TextEditingController industryController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController accountOwnerController = TextEditingController();
  final TextEditingController associatedContactsController = TextEditingController();
  final FocusNode accountNameFocusNode = FocusNode();
  final FocusNode industryFocusNode = FocusNode();
  final FocusNode phoneNumberFocusNode = FocusNode();
  final FocusNode accountNumberFocusNode = FocusNode();
  final FocusNode addressFocusNode = FocusNode();
  final FocusNode accountOwnerFocusNode = FocusNode();
  final FocusNode associatedContactsFocusNode = FocusNode();
  // final FocusNode _passwordFocusNode = FocusNode();
  

  String? priority;
  String? status;
  String _searchQuery = '';

  @override
  void dispose() {
    accountNameController.dispose();
    industryController.dispose();
    phoneNumberController.dispose();
    accountNumberController.dispose();
    addressController.dispose();
    accountOwnerController.dispose();
    associatedContactsController.dispose();
    accountNameFocusNode.dispose();
    industryFocusNode.dispose();
    phoneNumberFocusNode.dispose();
    accountNumberFocusNode.dispose();
    addressFocusNode.dispose();
    accountOwnerFocusNode.dispose();
    associatedContactsFocusNode.dispose();
    super.dispose();
  }

  Future<void> _updateAccountStatus(String accountId, String newStatus) async {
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
      await FirebaseFirestore.instance.collection('accounts').doc(accountId).update({
        'status': newStatus,
      });

      // Wait a moment to ensure the loading dialog is displayed before dismissing it
      await Future.delayed(const Duration(milliseconds: 500));
      // Dismiss loading indicator
      Navigator.pop(context);

      // Show success message
      showCustomToast(context, 'Account status updated successfully!');
    } catch (e) {
      // Dismiss loading indicator
      Navigator.pop(context);

      // Show error message
      showCustomToast(context, 'Failed to update account status: $e');
    }
  }

  Future<void> saveAccount() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final accountName = accountNameController.text.trim();
      final industry = industryController.text.trim();
      final phoneNumber = phoneNumberController.text.trim();
      final accountNumber = accountNumberController.text.trim();
      final address = addressController.text.trim();
      final accountOwner = accountOwnerController.text.trim();
      final associatedContacts = associatedContactsController.text.trim();

      if (accountName.isEmpty || industry.isEmpty || phoneNumber.isEmpty || address.isEmpty) {
        showCustomToast(context, 'Please fill all the required fields');

        return;
      }

      // Check for duplicate tasks
      final querySnapshot = await FirebaseFirestore.instance
          .collection('accounts')
          .where('uid', isEqualTo: user.uid)
          .where('accountName', isEqualTo: accountName)
          .where('industry', isEqualTo: industry)
          .where('phoneNumber', isEqualTo: phoneNumber)
          .where('accountNumber', isEqualTo: accountNumber)
          .where('address', isEqualTo: address)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        showCustomToast(context, 'Account with the same details already exists.');

        return;
      }

      await FirebaseFirestore.instance.collection('accounts').add({
        'accountName': accountName,
        'industry': industry,
        'phoneNumber': phoneNumber,
        'accountNumber': accountNumber,
        'address': address,
        'priority': priority ?? 'Medium',
        'status': status ?? 'Active',
        'accountOwner': accountOwner.isEmpty ? null : accountOwner,
        'associatedContacts': associatedContacts.isEmpty ? null : associatedContacts,
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      showCustomToast(context, 'Account added successfully!');

      // Clear all fields
      accountNameController.clear();
      industryController.clear();
      phoneNumberController.clear();
      accountNumberController.clear();
      addressController.clear();
      accountOwnerController.clear();
      associatedContactsController.clear();
      setState(() {
        priority = null;
        status = null;
      });

      Navigator.pop(context);
    } catch (e) {
      showCustomToast(context, 'Failed to save account: $e');

    }
  }

  Widget _buildAddAccountBottomSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        shrinkWrap: true,
        children: [
          const Text(
            'Add New Account',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B)),
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Account Name', controller: accountNameController,focusNode: accountNameFocusNode,onFieldSubmitted: ()=> requestFocus(industryFocusNode, context),),
          const SizedBox(height: 16),
          CustomTextField(label: 'Industry', controller: industryController,focusNode: industryFocusNode,onFieldSubmitted: ()=> requestFocus(phoneNumberFocusNode, context),),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Phone Number',
            controller: phoneNumberController,
            keyboardType: TextInputType.number,
            focusNode: phoneNumberFocusNode,onFieldSubmitted: ()=> requestFocus(accountNumberFocusNode, context),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Account Number',
            focusNode: accountNumberFocusNode,onFieldSubmitted: ()=> requestFocus(addressFocusNode, context),
            controller: accountNumberController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Address', controller: addressController,focusNode: addressFocusNode,onFieldSubmitted: ()=> requestFocus(accountOwnerFocusNode, context),),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Priority',
            items: const ['High', 'Medium', 'Low'],
            onChanged: (value) => setState(() => priority = value),
          ),
          const SizedBox(height: 16),
          CustomDropdownField(
            label: 'Status',
            items: const ['Active', 'In Active'],
            onChanged: (value) => setState(() => status = value),
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Account Owner (Optional)', controller: accountOwnerController,focusNode: accountOwnerFocusNode,),
          const SizedBox(height: 16),
          CustomTextField(label: 'Associated Contacts (Optional)', controller: associatedContactsController),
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
                onPressed: saveAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B263B),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Account'),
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
        title: const Text(
          'Accounts',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B263B) ,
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
                  .collection('accounts')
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

                var accounts = snapshot.data?.docs ?? [];

                final filteredAccounts = accounts.where((doc) {
                  final accountName = doc['accountName'] ?? '';
                  final matchesSearchQuery = accountName.toString().toLowerCase().contains(_searchQuery.toLowerCase());
                  final matchesPriority = priority == null ||
                  (doc['priority'] ?? 'Medium') == priority;
                  final matchesStatus =
                  status == null || (doc['status'] ?? 'Active') == status;

                  return matchesSearchQuery && matchesPriority && matchesStatus;
                }).toList();

                // Sort accounts based on priority, date, and status
                filteredAccounts.sort((a, b) {
                  // Check priority
                  Map<String, int> priorityMap = {'High': 3, 'Medium': 2, 'Low': 1};
                  int aPriority = priorityMap[a['priority']] ?? 2;  // Default to Medium
                  int bPriority = priorityMap[b['priority']] ?? 2;

                  // Priority check
                  if (aPriority != bPriority) return bPriority.compareTo(aPriority); // High priority first

                  // If priorities are equal, sort by creation date
                  DateTime aDate = (a['createdAt'] as Timestamp).toDate();
                  DateTime bDate = (b['createdAt'] as Timestamp).toDate();
                  int dateComparison = bDate.compareTo(aDate);  // Newer dates first
                  if (dateComparison != 0) return dateComparison;

                  // If priorities and dates are equal, check status (Inactive accounts last)
                  String aStatus = a['status'] ?? 'Active';
                  String bStatus = b['status'] ?? 'Active';
                  if (aStatus == 'In Active' && bStatus != 'In Active') return 1; // Push inactive accounts to the bottom
                  if (aStatus != 'In Active' && bStatus == 'In Active') return -1;

                  return 0;  // If all are equal, keep original order
                });

                if (filteredAccounts.isEmpty) {
                  return const Center(
                    child: Text(
                      ' No accounts available. \nClick + to add a account.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredAccounts.length,
                  itemBuilder: (context, index) {
                    final account = filteredAccounts[index];
                    final accountName = account['accountName'] ?? 'N/A';
                    final phoneNumber = account['phoneNumber'] ?? 'N/A';
                    final status = account['status'] ?? 'N/A';
                    final address = account['address'] ?? 'N/A';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AccountsDetailsPage(
                              accountId : account.id ,
                            ),
                          ),
                        );
                      },
                      child: CustomCardForDetail(
                        Title: accountName,
                        Label1: 'Phone',
                        Label1value: phoneNumber,
                        Label2: 'Status',
                        Label2value: status,
                        Label3: 'Address',
                        Label3value: address,
                        showDropdown: true,
                        dropdownItems: const ['Active', 'In Active'],
                        onDropdownItemSelected: (newStatus) {
                          if (newStatus != status) {
                            _updateAccountStatus(account.id, newStatus);
                          }
                        },
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Confirm Deletion'),
                                content: const Text('Are you sure you want to delete this account?'),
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
                                            .collection('accounts')
                                            .doc(account.id) // Use the account document ID
                                            .delete();

                                        // Show success message
                                        showCustomToast(context, 'Account deleted successfully!');

                                      } catch (e) {
                                        // Handle any errors
                                        showCustomToast(context, 'Failed to delete account: $e');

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
              return _buildAddAccountBottomSheet(context);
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
                          label: 'Active',
                          isSelected: selectedStatus == 'Active',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'Active';
                            });
                          },
                        ),
                        _buildFilterButton(
                          label: 'In Active',
                          isSelected: selectedStatus == 'In Active',
                          onTap: () {
                            setState(() {
                              selectedStatus = 'In Active';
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