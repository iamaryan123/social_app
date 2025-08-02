import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/CustomWidgets/toast_bar.dart';
import 'package:social_app/MainScreens/login_page.dart';
import 'package:social_app/OtherScreens/AccountsScreen/accounts_screen.dart';
import 'package:social_app/OtherScreens/CallsScreen/calls_screen.dart';
import 'package:social_app/OtherScreens/ContactsScreen/contacts_screen.dart';
import 'package:social_app/OtherScreens/DealsScreen/deals_screen.dart';
import 'package:social_app/OtherScreens/Employee/employee.dart';
import 'package:social_app/OtherScreens/HomeScreen/home_screen.dart';
import 'package:social_app/OtherScreens/LeadsScreen/leads_screen.dart';
import 'package:social_app/OtherScreens/MeetingsScreen/meetings_screen.dart';
import 'package:social_app/OtherScreens/SettingsScreen/settings_screen.dart';
import 'package:social_app/OtherScreens/TasksScreen/tasks_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'auto_selection.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentIndex = 2; // Default to Home
  String _firstName = '';
  String _lastName = '';
  String _email = '';
  final String _profileImage = 'assets/images/def_prf.png'; // Set the profile image manually

  final List<Widget> _pages = [
    const LeadsScreen(),
    const TasksScreen(),
    const HomeScreen(),
    const MeetingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData(); // Load user data when the page is initialized
  }

  Future<void> _loadUserData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _email = user.email ?? 'No email';
      });

      // Fetch additional user data (first name, last name)
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          setState(() {
            _firstName = userDoc['firstName'] ?? '';
            _lastName = userDoc['lastName'] ?? '';
            // Profile image is now manually set from assets, no need to fetch it
          });
        }
      } catch (e) {
        print('Error loading user data: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle(),
            style: const TextStyle(color: Colors.white , fontWeight: FontWeight.bold),
        ),
        backgroundColor: _getAppBarColor(),
        automaticallyImplyLeading: false,
      ),
      body: WillPopScope(
        onWillPop: () async {
          if (_currentIndex == 2) {
            // If we're on the Home screen, exit the app
            return true;
          } else {
            // If we're on other screens, navigate to the Home screen
            setState(() {
              _currentIndex = 2;
            });
            return false; // Prevent the default back navigation
          }
        },
        child: _pages[_currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF1B263B),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 4) {
            _showMoreOptions(context,user); // Open the bottom sheet for "More"
          } else {
            setState(() {
              _currentIndex = index;
            });
          }
        },
        items: const  [
           BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.arrowTrendUp),
            //icon: Icon(Icons.trending_up),
            label: 'Leads',
          ),
          BottomNavigationBarItem(
            icon: FaIcon(FontAwesomeIcons.tasks),
            //icon: Icon(Icons.task),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
           // icon: Icon(Icons.home),
            icon: FaIcon(FontAwesomeIcons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
        //    icon: Icon(Icons.contacts),
            icon: FaIcon(FontAwesomeIcons.calendarCheck),
            label: 'Meetings',
          ),
          BottomNavigationBarItem(
         //   icon: Icon(Icons.grid_view),
            icon: FaIcon(FontAwesomeIcons.gripHorizontal),
            label: 'More',
          ),
        ],
      ),
    );
  }

  void _showMoreOptions(BuildContext context, User? user) {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      isScrollControlled: true, // Makes the bottom sheet expand fully
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7, // Show 70% of the screen height
          maxChildSize: 0.9, // Allow scrolling to 90% of screen height
          minChildSize: 0.4, // Minimum height is 40%
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Section
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: AssetImage(_profileImage), // Use the manually set image
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _firstName.isNotEmpty || _lastName.isNotEmpty
                                  ? '$_firstName ${_lastName.isNotEmpty ? _lastName : ''}'
                                  : 'Name not set',
                              style: const TextStyle(fontSize: 20, color: Color(0xFF1B263B),fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _email,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  // CRM Options
                  _buildOptionItem(FontAwesomeIcons.contactBook,
                      "Contacts"),
                  (user != null && user.email == 'info@technosofts.net') ?_buildOptionItem(FontAwesomeIcons.person, "Employees") : SizedBox.shrink(),

                  _buildOptionItem(FontAwesomeIcons.phone, "Calls"),
                  _buildOptionItem(FontAwesomeIcons.userTie, "Accounts"),
                  _buildOptionItem(FontAwesomeIcons.handshake, "Deals"),
                  const Divider(),
                  _buildOptionItem(FontAwesomeIcons.gear, "Settings"),
                  const Divider(),
                  _buildOptionItem(FontAwesomeIcons.rightFromBracket, "Logout", isLogout: true),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _getAppBarTitle() {
    switch (_currentIndex) {
      case 0:
        return 'Leads';
      case 1:
        return 'Tasks';
      case 2:
        return 'Home';
      case 3:
        return 'Meetings';
      default:
        return 'CRM App';
    }
  }

  Color _getAppBarColor() {
    switch (_currentIndex) {
      case 0:
        return const Color(0xFF1B263B); // Leads screen color
      case 1:
        return const Color(0xFF1B263B); // Tasks screen color
      case 2:
        return const Color(0xFF1B263B); // Home screen color
      case 3:
        return const Color(0xFF1B263B); // Contacts screen color
      default:
        return const Color(0xFF1B263B); // Default color
    }
  }

  Widget _buildOptionItem(IconData icon, String title, {bool isLogout = false}) {
    return ListTile(
      leading: Icon(icon, color: isLogout ? Colors.red : const Color(0xFF1B263B)),
      title: Text(
        title,
        style: TextStyle(color: isLogout ? Colors.red : Colors.black),
      ),
      onTap: () {
        Navigator.pop(context); // Close the bottom sheet
        if (isLogout) {
          _handleLogout(); // Call logout logic
        } else {
          _navigateToPage(title); // Navigate to the respective page
        }
      },
    );
  }

  // Handles navigation logic based on option title
  void _navigateToPage(String title) {
    switch (title) {
      case "Contacts":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ContactsScreen()),
        );
        break;
      case "Employees":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) =>  EmployeesScreen()),
        );
        break;
      case "Calls":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CallsScreen()),
        );
        break;

      case "Accounts":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AccountsScreen()),
        );
        break;

      case "Deals":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const DealsScreen()),
        );
        break;

      case "Settings":
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;

      default:
      // Handle unexpected cases
        break;
    }
  }

  // Placeholder for logout functionality with confirmation dialog
  void _handleLogout() {
    // Show confirmation dialog before logging out
    showDialog(
      context: context,
      barrierDismissible: false, // Prevent closing the dialog by tapping outside
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Log Out"),
          content: const Text("Are you sure you want to log out?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog (cancel logout)
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
                _performLogout(); // Call logout logic
              },
              child: const Text("Log Out"),
            ),
          ],
        );
      },
    );
  }

  void _performLogout() async {
    try {
      // Sign out from Firebase Authentication
      await FirebaseAuth.instance.signOut();

      // Show a message indicating logout success
      showCustomToast(context, 'Logged out successfully!');

      // Optionally, navigate to the login page after logging out
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) =>  AuthSelectionScreen()), // Replace with your actual LoginPage widget
      );
    } catch (e) {
      // Handle errors during sign-out if any
      showCustomToast(context, 'Error logging out: $e');

    }
  }
}