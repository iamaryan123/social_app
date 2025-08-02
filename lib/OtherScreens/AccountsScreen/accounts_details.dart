import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomWidgets/modules_main_page.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';

class AccountsDetailsPage extends StatefulWidget {
  final String accountId;

  const AccountsDetailsPage({
    super.key,
    required this.accountId,
  });

  @override
  State<AccountsDetailsPage> createState() => _AccountsDetailsPageState();
}

class _AccountsDetailsPageState extends State<AccountsDetailsPage> {
  final TextEditingController _accountNameController = TextEditingController();
  final TextEditingController _industryController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _accountOwnerController = TextEditingController();
  final TextEditingController _associatedContactsController = TextEditingController();
  String? _priority;
  String? _status;

  bool _isLoading = true;

  // To store initial values for comparison
  Map<String, dynamic> _initialValues = {};

  @override
  void initState() {
    super.initState();
    _fetchAccountDetails();
  }

  Future<void> _fetchAccountDetails() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('accounts')
          .doc(widget.accountId)
          .get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _initialValues = {
          'accountName': data['accountName'] ?? '',
          'industry': data['industry'] ?? '',
          'phoneNumber': data['phoneNumber'] ?? '',
          'accountNumber': data['accountNumber'] ?? '',
          'address': data['address'] ?? '',
          'accountOwner': data['accountOwner'] ?? '',
          'associatedContacts': data['associatedContacts'] ?? '',
          'priority': data['priority'] ?? '',
          'status': data['status'] ?? '',
        };

        _accountNameController.text = _initialValues['accountName'];
        _industryController.text = _initialValues['industry'];
        _phoneNumberController.text = _initialValues['phoneNumber'];
        _accountNumberController.text = _initialValues['accountNumber'];
        _addressController.text = _initialValues['address'];
        _accountOwnerController.text = _initialValues['accountOwner'];
        _associatedContactsController.text = _initialValues['associatedContacts'];
        _priority = _initialValues['priority'];
        _status = _initialValues['status'];
      }
    } catch (e) {
      print("Error fetching account details: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateLeadDetails() async {
    Map<String, dynamic> updatedValues = {
      'accountName': _accountNameController.text,
      'industry': _industryController.text,
      'phoneNumber': _phoneNumberController.text,
      'accountNumber': _accountNumberController.text,
      'address': _addressController.text,
      'accountOwner': _accountOwnerController.text.isNotEmpty ? _accountOwnerController.text : null,
      'associatedContacts': _associatedContactsController.text.isNotEmpty ? _associatedContactsController.text : null,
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
          .collection('accounts')
          .doc(widget.accountId)
          .update(updatedValues);

      showCustomToast(context, 'Account details updated successfully!');
      _initialValues = updatedValues; // Update initial values after successful save
    } catch (e) {
      showCustomToast(context, 'Failed to update account: $e');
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
          'Account Details',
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
                label: 'Account Name',
                controller: _accountNameController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Industry',
                controller: _industryController
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Phone',
                controller: _phoneNumberController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Account Number',
                controller: _accountNumberController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Address',
                controller: _addressController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Account Owner',
                controller: _accountOwnerController,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Associated Contact',
                controller: _associatedContactsController,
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
                  DropdownMenuItem(value: 'Active', child: Text('Active')),
                  DropdownMenuItem(value: 'In Active', child: Text('In Active')),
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
