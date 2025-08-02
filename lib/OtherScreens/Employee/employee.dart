// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
//
// import '../../CustomWidgets/modules_main_page.dart';
// import '../../CustomWidgets/toast_bar.dart';
// import '../../Utils/email_js.dart';
// import '../../Utils/utils.dart';
//
// class EmployeesScreen extends StatefulWidget {
//   const EmployeesScreen({super.key});
//
//   @override
//   State<EmployeesScreen> createState() => _EmployeesScreenState();
// }
//
// class _EmployeesScreenState extends State<EmployeesScreen> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final TextEditingController searchController = TextEditingController();
//   final TextEditingController firstNameController = TextEditingController();
//   final TextEditingController lastNameController = TextEditingController();
//   final TextEditingController contactController = TextEditingController();
//   final TextEditingController mailController = TextEditingController();
//   final TextEditingController userNameController = TextEditingController();
//
//   final FocusNode firstNameFocusNode = FocusNode();
//   final FocusNode lastNameFocusNode = FocusNode();
//   final FocusNode contactFocusNode = FocusNode();
//   final FocusNode mailFocusNode = FocusNode();
//   final FocusNode userNameFocusNode = FocusNode();
//
//   @override
//   void dispose() {
//     // Dispose controllers and focus nodes
//     firstNameController.dispose();
//     lastNameController.dispose();
//     contactController.dispose();
//     mailController.dispose();
//     userNameController.dispose();
//     firstNameFocusNode.dispose();
//     lastNameFocusNode.dispose();
//     contactFocusNode.dispose();
//     mailFocusNode.dispose();
//     userNameFocusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Employees"),
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(50),
//           child: Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: TextField(
//               controller: searchController,
//               decoration: const InputDecoration(
//                 hintText: "Search employees...",
//                 prefixIcon: Icon(Icons.search),
//                 border: OutlineInputBorder(),
//               ),
//               onChanged: (value) {
//                 // Add your search logic here if necessary
//               },
//             ),
//           ),
//         ),
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection('employees').snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.hasData) {
//             final employees = snapshot.data!.docs;
//             return ListView.builder(
//               itemCount: employees.length,
//               itemBuilder: (context, index) {
//                 final employee = employees[index];
//                 return ListTile(
//                   title: Text(employee['name']),
//                   subtitle: Text(employee['position']),
//                   trailing: Text(employee['status'] ? "Active" : "Inactive"),
//                 );
//               },
//             );
//           }
//           return const Center(child: CircularProgressIndicator());
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           showAboutDialog(context: context,children: [
//               _buildAddTaskBottomSheet(context),
//           ],
//             applicationName: '',
//             applicationLegalese: '',
//           );
//         },
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
//
//   Widget _buildAddTaskBottomSheet(BuildContext context) {
//     final List<String> positions = ['Developer', 'Designer', 'Manager'];
//     String? selectedPosition;
//
//     return Padding(
//       padding: const EdgeInsets.all(5),
//       child: SingleChildScrollView(
//         child: Column(
//           // mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Add New Employee',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B263B)),
//             ),
//             const SizedBox(height: 16),
//             CustomTextField(
//               label: 'User Name',
//               controller: userNameController,
//               focusNode: userNameFocusNode,
//               onFieldSubmitted: () => requestFocus(contactFocusNode, context),
//             ),
//             const SizedBox(height: 16),
//             CustomTextField(
//               label: 'Contact No.',
//               controller: contactController,
//               focusNode: contactFocusNode,
//               onFieldSubmitted: () => requestFocus(mailFocusNode, context),
//               keyboardType: TextInputType.number,
//               inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//             ),
//             const SizedBox(height: 16),
//             CustomTextField(
//               label: 'Mail',
//               controller: mailController,
//               focusNode: mailFocusNode,
//               onFieldSubmitted: () => requestFocus(contactFocusNode, context),
//             ),
//             const SizedBox(height: 16),
//             DropdownButtonFormField<String>(
//               value: selectedPosition,
//               items: positions
//                   .map((position) => DropdownMenuItem(
//                 value: position,
//                 child: Text(position),
//               ))
//                   .toList(),
//               onChanged: (value) => selectedPosition = value,
//               decoration: const InputDecoration(labelText: "Position"),
//             ),
//             const SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.pop(context);
//                     userNameController.clear();
//                     mailController.clear();
//                     contactController.clear();
//                   },
//                   style: ElevatedButton.styleFrom(
//                     minimumSize: const Size(25, 30),
//                     backgroundColor: Colors.grey[400],
//                     foregroundColor: Colors.white,
//                   ),
//                   child: const Text('Cancel'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     // Check for uniqueness of username, email, and phone
//                     QuerySnapshot usernameQuery = await _firestore
//                         .collection('users')
//                         .where('username', isEqualTo: userNameController.text)
//                         .get();
//                     QuerySnapshot emailQuery = await _firestore
//                         .collection('users')
//                         .where('email', isEqualTo: mailController.text)
//                         .get();
//                     QuerySnapshot phoneQuery = await _firestore
//                         .collection('users')
//                         .where('phone', isEqualTo: contactController.text)
//                         .get();
//
//                     if (usernameQuery.docs.isNotEmpty) {
//                       showCustomToast(context, 'Username is already in use.');
//                     } else if (emailQuery.docs.isNotEmpty) {
//                       showCustomToast(context, 'Email is already in use.');
//                     } else if (phoneQuery.docs.isNotEmpty) {
//                       showCustomToast(context, 'Phone number is already in use.');
//                     }else{
//                     final employeeId =
//                         FirebaseFirestore.instance.collection('employees').doc().id;
//
//                     // Add employee to Firestore
//                     await FirebaseFirestore.instance.collection('employees').doc(employeeId).set({
//                       'name': userNameController.text,
//                       'position': selectedPosition,
//                       'email': mailController.text,
//                       'employeeId': employeeId,
//                       'status': true,
//                     });
//
//                     await FirebaseFirestore.instance.collection('users').doc(employeeId).set({
//                       'username': userNameController.text,
//                       'email': mailController.text,
//                       'phone': contactController.text,
//                       'uid': employeeId,
//                       'role':'employee',
//                       'firstName': '',
//                       'lastName': '',
//                       'profilePicture': '',
//                     });
//
//                     // Add assignedEmployeeId to admin collection
//                     await _firestore.collection('admin').doc('adminDocumentId').set({
//                       'assignedEmployeeId': FieldValue.arrayUnion([employeeId]),
//                     }, SetOptions(merge: true));
//
//                     // Send email to the employee
//                     bool emailSent = await EmailJS.instance.sendMail(
//                       subject: 'Welcome to the Company',
//                       fromName: 'HR Team',
//                       toMail: mailController.text,
//                       message: '''
// Hi ${userNameController.text},
//
// Welcome to the company as our new $selectedPosition. Here are your details:
//
// - Employee ID: $employeeId
// - Position: $selectedPosition
//
// Feel free to reach out if you have any questions.
//
// Best regards,
// HR Team
//               ''',
//                     );
//
//                     // Show a confirmation dialog
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                           content: Text(
//                               emailSent ? "Email sent to ${mailController.text} successfully!" : "Failed to send email. Please try again.")),
//                     );
//
//                     Navigator.of(context).pop();
//                     userNameController.clear();
//                     mailController.clear();
//                     contactController.clear();
//                   }},
//                   style: ElevatedButton.styleFrom(
//                     minimumSize: const Size(25, 30),
//                     backgroundColor: const Color(0xFF1B263B),
//                     foregroundColor: Colors.white,
//                   ),
//                   child: const Text('Save Task'),
//                 ),
//                 const SizedBox(width: 10,),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Utils/email_js.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _mailController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _userNameController.dispose();
    _contactController.dispose();
    _mailController.dispose();
    super.dispose();
  }

  Future<void> _deleteEmployee(String employeeId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this employee?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firestore.collection('employees').doc(employeeId).delete();
        await _firestore.collection('users').doc(employeeId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Employee deleted successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting employee: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Employee Management"),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search employees...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                filled: true,
                fillColor: Colors.grey[200],
              ),
              onChanged: (value) {},
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('employees').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No employees found'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: snapshot.data!.docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return EmployeeCard(
                      name: data['name'],
                      position: data['position'],
                      status: data['status'],
                      email: data['email'],
                      onDelete: () => _deleteEmployee(doc.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEmployeeSheet(context),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Add Employee', style: TextStyle(color: Colors.white)),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }

  void _showAddEmployeeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 24,
        ),
        child: AddEmployeeForm(
          firestore: _firestore,
          userNameController: _userNameController,
          contactController: _contactController,
          mailController: _mailController,
        ),
      ),
    );
  }
}

class EmployeeCard extends StatelessWidget {
  final String name;
  final String position;
  final bool status;
  final String email;
  final VoidCallback onDelete;

  const EmployeeCard({
    required this.name,
    required this.position,
    required this.status,
    required this.email,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
                backgroundColor: Colors.blue[100],
                child: Text(name.substring(0, 1))),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      )),
                  const SizedBox(height: 4),
                  Text(position,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      )),
                  const SizedBox(height: 4),
                  Text(email,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      )),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red[300]),
              onPressed: onDelete,
            ),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: status ? Colors.green : Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddEmployeeForm extends StatefulWidget {
  final FirebaseFirestore firestore;
  final TextEditingController userNameController;
  final TextEditingController contactController;
  final TextEditingController mailController;

  const AddEmployeeForm({
    required this.firestore,
    required this.userNameController,
    required this.contactController,
    required this.mailController,
    super.key,
  });

  @override
  State<AddEmployeeForm> createState() => _AddEmployeeFormState();
}

class _AddEmployeeFormState extends State<AddEmployeeForm> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedPosition;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Add New Employee',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _buildTextFormField(
              controller: widget.userNameController,
              label: 'Username',
              icon: Icons.person,
              validator: (value) => value!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: widget.contactController,
              label: 'Contact Number',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) => value!.length < 10 ? 'Invalid number' : null,
            ),
            const SizedBox(height: 16),
            _buildTextFormField(
              controller: widget.mailController,
              label: 'Email Address',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) =>
              !value!.contains('@') ? 'Invalid email' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Position',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: const Icon(Icons.work),
              ),
              items: const [
                DropdownMenuItem(value: 'Developer', child: Text('Developer')),
                DropdownMenuItem(value: 'Designer', child: Text('Designer')),
                DropdownMenuItem(value: 'Manager', child: Text('Manager')),
              ],
              onChanged: (value) => _selectedPosition = value,
              validator: (value) => value == null ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Save Employee',
                  style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        prefixIcon: Icon(icon),
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      // Check for existing users
      final usernameQuery = await widget.firestore.collection('users')
          .where('username', isEqualTo: widget.userNameController.text)
          .get();

      final emailQuery = await widget.firestore.collection('users')
          .where('email', isEqualTo: widget.mailController.text)
          .get();

      final phoneQuery = await widget.firestore.collection('users')
          .where('phone', isEqualTo: widget.contactController.text)
          .get();

      if (usernameQuery.docs.isNotEmpty) {
        throw 'Username already exists';
      }
      if (emailQuery.docs.isNotEmpty) {
        throw 'Email already exists';
      }
      if (phoneQuery.docs.isNotEmpty) {
        throw 'Phone number already exists';
      }

      final employeeId = widget.firestore.collection('employees').doc().id;

      // Create employee document
      await widget.firestore.collection('employees').doc(employeeId).set({
        'name': widget.userNameController.text,
        'position': _selectedPosition,
        'email': widget.mailController.text,
        'employeeId': employeeId,
        'status': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Create user document
      await widget.firestore.collection('users').doc(employeeId).set({
        'username': widget.userNameController.text,
        'email': widget.mailController.text,
        'phone': widget.contactController.text,
        'uid': employeeId,
        'role': 'employee',
        'firstName': '',
        'lastName': '',
        'profilePicture': '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update admin document
      await widget.firestore.collection('admin').doc('adminDocumentId').set({
        'assignedEmployeeIds': FieldValue.arrayUnion([employeeId]),
      }, SetOptions(merge: true));

      // Send welcome email
      final emailResult = await EmailJS.instance.sendMail(
        toMail: widget.mailController.text,
        subject: 'Welcome to Our Company',
        message: '''
        Hi ${widget.userNameController.text},
        
        Welcome to the team! Here are your credentials:
        
        Employee ID: $employeeId
        Position: $_selectedPosition
        
        Please contact HR if you have any questions.
        
        Best regards,
        HR Department
        ''',
        fromName: 'HR Department',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(emailResult
              ? 'Employee added & email sent successfully!'
              : 'Employee added but email failed to send'),
          backgroundColor: emailResult ? Colors.green : Colors.orange,
        ),
      );

      Navigator.pop(context);
      widget.userNameController.clear();
      widget.contactController.clear();
      widget.mailController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }
}