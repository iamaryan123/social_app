import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/CustomCards/contact_list_card.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/search_bar.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/OtherScreens/ContactsScreen/contact_details.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  String _searchQuery = '';


  final contactNameController = TextEditingController();
  final phoneController = TextEditingController();
  final countryController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();
  final emailController = TextEditingController();

  @override
  void dispose() {
    contactNameController.dispose();
    phoneController.dispose();
    countryController.dispose();
    cityController.dispose();
    addressController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> saveContact() async {
    // Original saveContact logic unchanged.
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final contactName = contactNameController.text.trim();
      final phone = phoneController.text.trim();
      final country = countryController.text.trim();
      final city = cityController.text.trim();
      final address = addressController.text.trim();
      final email = emailController.text.trim();

      if (contactName.isEmpty || phone.isEmpty || country.isEmpty || city.isEmpty) {
        showCustomToast(context, 'Please fill all the required fields');

        return;
      }

      // Check for duplicate tasks
      final querySnapshot = await FirebaseFirestore.instance
          .collection('contacts')
          .where('uid', isEqualTo: user.uid)
          .where('phone', isEqualTo: phone)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        showCustomToast(context, 'Contact with the same phone already exists.');

        return;
      }

      await FirebaseFirestore.instance.collection('contacts').add({
        'contactName': contactName,
        'phone': phone,
        'country': country,
        'city': city,
        'address': address,
        'email': email, // Optional
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      showCustomToast(context, 'Contact added successfully!');

      // Clear all fields
      contactNameController.clear();
      phoneController.clear();
      countryController.clear();
      cityController.clear();
      addressController.clear();
      emailController.clear();

      Navigator.pop(context);
    } catch (e) {
      showCustomToast(context, 'Failed to save contact: $e');
    }
  }

  Widget _buildAddContactBottomSheet(BuildContext context) {
    // Original Bottom Sheet logic unchanged.
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        shrinkWrap: true,
        children: [
          const Text(
            'Add New Contact',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B)),
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Contact Name', controller: contactNameController),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Phone',
            controller: phoneController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),
          CustomTextField(label: 'Country', controller: countryController),
          const SizedBox(height: 16),
          CustomTextField(label: 'City', controller: cityController),
          const SizedBox(height: 16),
          CustomTextField(label: 'Address (Optional)', controller: addressController),
          const SizedBox(height: 16),
          CustomTextField(
            label: 'Email (Optional)',
            controller: emailController,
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
                onPressed: saveContact,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B263B),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Save Contact'),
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
          'Contacts',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1B263B),
        automaticallyImplyLeading: false, // Hides the back icon
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          CustomSearchBarWidget(
            onSearch: (query) {
              setState(() {
                _searchQuery = query;
              });
            },
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('contacts')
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

                var contacts = snapshot.data?.docs ?? [];

                if (_searchQuery.isNotEmpty) {
                  contacts = contacts.where((doc) {
                    final contactName = (doc['contactName'] ?? '').toLowerCase();
                    final phone = (doc['phone'] ?? '').toLowerCase();
                    return contactName.contains(_searchQuery.toLowerCase()) ||
                        phone.contains(_searchQuery.toLowerCase());
                  }).toList();
                }

                if (contacts.isEmpty) {
                  return const Center(
                    child: Text(
                      ' No contacts available. \nClick + to add a contact.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    final contactName = contact['contactName'] ?? 'N/A';
                    final phone = contact['phone'] ?? 'N/A';
                    final city = contact['city'] ?? 'N/A';
                    final createdAt = (contact['createdAt'] as Timestamp?)?.toDate().toLocal().toString().split(' ')[0] ?? 'N/A';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ContactsDetailsPage(
                              contactId : contact.id,
                            ),
                          ),
                        );
                      },

                      child: CustomCardContact(
                        Title: contactName,
                        Label1: 'Phone',
                        Label1value: phone,
                        Label2: 'City',
                        Label2value: city,
                        Label3: 'Added On',
                        Label3value: createdAt,
                        showDropdown: false, // Disable the dropdown
                        dropdownItems: const [], // Provide an empty list for dropdownItems
                        onDropdownItemSelected: (String selectedItem) {
                          // Dropdown callback (won't be called if showDropdown is false)
                          print("Selected: $selectedItem");
                        },  // No dropdown item selection callback
                        onDelete: () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Confirm Deletion'),
                                content: const Text('Are you sure you want to delete this contact?'),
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
                                            .collection('contacts')
                                            .doc(contact.id) // Use the account document ID
                                            .delete();

                                        // Show success message
                                        showCustomToast(context, 'Contact deleted successfully!');
                                      } catch (e) {
                                        // Handle any errors
                                        showCustomToast(context, 'Failed to delete contact: $e');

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
              return _buildAddContactBottomSheet(context);
            },
          );
        },
        backgroundColor: Colors.white,
        child: const FaIcon(FontAwesomeIcons.plus, color: Color(0xFF1B263B)),
      ),
    );
  }
}