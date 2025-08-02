import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:social_app/CustomWidgets/loading_indicator.dart';
import 'package:social_app/CustomCards/home_lists_card.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../Utils/prefs.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now(); // Initialize with today's date
  List<DateTime> _markedDates = [];
  bool _isLoading = true;
  List<Map<String, dynamic>> _todayData = []; // Store today's data
  String _employeeId = '';
  String _role = '';

  @override
  void initState() {
    super.initState();
    _controller = EasyDatePickerController();
    _loadMarkedDates();
    _loadEmployeeId();
    _fetchTodayData(); // Fetch data for today's date
  }

  Future<void> _fetchTodayData() async {
    if (_selectedDay != null) {
      _todayData = await _fetchDataForSelectedDate(_selectedDay!);
      setState(() {});
    }
  }

  Future<void> _loadMarkedDates() async {
    _markedDates = await _getMarkedDates();
    setState(() {
      _isLoading = false;
    });
  }

  // Load employee ID and role from shared preferences
  void _loadEmployeeId() async {
    String? employeeId = await PrefsService.getEmployeeId();
    if (employeeId != null) {
      setState(() {
        _employeeId = employeeId;
      });
      _loadUserRole(employeeId);
    }
  }

  // Fetch the user's role (admin/employee) from Firestore
  Future<void> _loadUserRole(String employeeId) async {
    var userDoc = await FirebaseFirestore.instance.collection('users').doc(employeeId).get();
    if (userDoc.exists) {
      setState(() {
        _role = userDoc['role'] ?? 'employee';
      });
    }
  }

  Future<List<Map<String, dynamic>>> _fetchDataForSelectedDate(DateTime selectedDay) async {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final selectedDateOnly = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);

    final tasksQuery = _role == 'admin'
        ? FirebaseFirestore.instance.collection('tasks').where('uid', isEqualTo: uid).get() // Admin sees all tasks
        : FirebaseFirestore.instance.collection('employees')
        .doc(_employeeId)
        .collection('tasks').get(); // Employee sees their tasks

    final meetingsQuery = _role == 'admin'
        ? FirebaseFirestore.instance.collection('meetings').where('uid', isEqualTo: uid).get() // Admin sees all meetings
        : FirebaseFirestore.instance.collection('employees')
        .doc(_employeeId)
        .collection('meetings').get(); // Employee sees their meetings

    final callsQuery = _role == 'admin'
        ? FirebaseFirestore.instance.collection('calls').where('uid', isEqualTo: uid).get() // Admin sees all calls
        : FirebaseFirestore.instance.collection('employees')
        .doc(_employeeId)
        .collection('calls').get(); // Employee sees their calls

    final tasks = await tasksQuery;
    final meetings = await meetingsQuery;
    final calls = await callsQuery;

    List<Map<String, dynamic>> data = [];

    // Parse tasks
    for (var doc in tasks.docs) {
      final dueDate = DateTime.parse(doc['dueDate']);
      if (isSameDay(dueDate, selectedDateOnly)) {
        data.add({
          'type': 'task',
          'title': doc['taskName'],
          'status': doc['status'],
          'priority': doc['priority'],
          'date': doc['dueDate'],
        });
      }
    }

    // Parse meetings
    for (var doc in meetings.docs) {
      final meetingDate = DateTime.parse(doc['date']);
      if (isSameDay(meetingDate, selectedDateOnly)) {
        data.add({
          'type': 'meeting',
          'title': doc['meetingTitle'],
          'time': doc['time'],
          'location': doc['location'],
          'date': doc['date'],
        });
      }
    }

    // Parse calls
    for (var doc in calls.docs) {
      final callDate = DateTime.parse(doc['date']);
      if (isSameDay(callDate, selectedDateOnly)) {
        data.add({
          'type': 'call',
          'title': doc['callTitle'],
          'time': doc['time'],
          'participant': doc['participant'],
          'date': doc['date'],
        });
      }
    }

    return data;
  }

  Future<List<DateTime>> _getMarkedDates() async {
    final String uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final tasksQuery = _role == 'admin'
        ? await FirebaseFirestore.instance.collection('tasks').where('uid', isEqualTo: uid).get() // Admin sees all tasks
        : await FirebaseFirestore.instance.collection('employees')
        .doc(_employeeId)
        .collection('tasks').get(); // Employee sees their tasks

    final meetingsQuery = _role == 'admin'
        ? await FirebaseFirestore.instance.collection('meetings').where('uid', isEqualTo: uid).get() // Admin sees all meetings
        : await FirebaseFirestore.instance.collection('employees')
        .doc(_employeeId)
        .collection('meetings').get(); // Employee sees their meetings

    final callsQuery = _role == 'admin'
        ? await FirebaseFirestore.instance.collection('calls').where('uid', isEqualTo: uid).get() // Admin sees all calls
        : await FirebaseFirestore.instance.collection('employees')
        .doc(_employeeId)
        .collection('calls').get(); // Employee sees their calls

    Set<DateTime> markedDates = {};

    // Add tasks
    for (var doc in tasksQuery.docs) {
      DateTime dueDate = DateTime.parse(doc['dueDate']);
      markedDates.add(DateTime(dueDate.year, dueDate.month, dueDate.day));
    }

    // Add meetings
    for (var doc in meetingsQuery.docs) {
      DateTime meetingDate = DateTime.parse(doc['date']);
      markedDates.add(DateTime(meetingDate.year, meetingDate.month, meetingDate.day));
    }

    // Add calls
    for (var doc in callsQuery.docs) {
      DateTime callDate = DateTime.parse(doc['date']);
      markedDates.add(DateTime(callDate.year, callDate.month, callDate.day));
    }

    return markedDates.toList();
  }

  final _now = DateTime.now();
  DateTime _selectedDate = DateTime.now();
  late final EasyDatePickerController _controller;


  @override
  void dispose() {
    // do not forget to dispose the controller
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Calendar Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              children: [
            Theme(
            data: Theme.of(context)
                .copyWith(colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFF1B263A))),
        child: Builder(
        builder: (context) {
      return EasyTheme(
        data: EasyTheme.of(context).copyWith(
          timelineOptions: const TimelineOptions(
            height: 64.0,
          ),
          currentDayShape: const WidgetStatePropertyAll(CircleBorder()),
          dayShape: const WidgetStatePropertyAll(CircleBorder()),
          dayBorder: WidgetStatePropertyAll(
            BorderSide(
              color: Colors.teal.shade50,
            ),
          ),
        ),
                  child: EasyDateTimeLinePicker(
                    monthYearPickerOptions: MonthYearPickerOptions(),
                    timelineOptions: TimelineOptions(height: 70,),
                    dayElementsOrder: [BottomDayElement(),DayElement.middle(),],
                    controller: _controller,
                    firstDate: DateTime.utc(2000, 1, 1),
                    lastDate: DateTime.utc(2100, 12, 31),
                    focusedDate: _selectedDate,
                    physics: BouncingScrollPhysics(),

                    // currentDate: DateTime.now(),
                    onDateChange: (selectedDate) {
                      setState(() {
                        _selectedDate = selectedDate;
                        _selectedDay = selectedDate;
                        _focusedDay = selectedDate;
                      });
                    },
                  ),
                );})),

                // TableCalendar(
                //   firstDay: DateTime.utc(2000, 1, 1),
                //   lastDay: DateTime.utc(2100, 12, 31),
                //   focusedDay: _focusedDay,
                //   calendarFormat: CalendarFormat.twoWeeks,
                //   selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                //   onDaySelected: (selectedDay, focusedDay) {
                //     setState(() {
                //       _selectedDay = selectedDay;
                //       _focusedDay = focusedDay;
                //     });
                //   },
                //   calendarStyle: const CalendarStyle(
                //     todayDecoration: BoxDecoration(
                //       color: Color(0xFF1B263B),
                //       shape: BoxShape.circle,
                //     ),
                //     selectedDecoration: BoxDecoration(
                //       color: Colors.deepOrange,
                //       shape: BoxShape.circle,
                //     ),
                //     markerDecoration: BoxDecoration(
                //       color: Color(0xFF1B263B),
                //       shape: BoxShape.circle,
                //     ),
                //   ),
                //   calendarBuilders: CalendarBuilders(
                //     markerBuilder: (context, day, events) {
                //       if (_markedDates.contains(DateTime(day.year, day.month, day.day))) {
                //         return Positioned(
                //           bottom: 1,
                //           child: Container(
                //             width: 6,
                //             height: 6,
                //             decoration: const BoxDecoration(
                //               color: Color(0xFF1B263B),
                //               shape: BoxShape.circle,
                //             ),
                //           ),
                //         );
                //       }
                //       return const SizedBox.shrink();
                //     },
                //   ),
                //   headerStyle: const HeaderStyle(
                //     formatButtonVisible: false, // Removes "Week" or "Month" text and button
                //     titleCentered: true,
                //   ),
                // ),

              ],
            ),
          ),
          const Divider(thickness: 2, color: Colors.grey),
          // Display tasks, meetings, or calls for the selected date or today
          Expanded(
            child: _selectedDay == DateTime.now()
                ? ListView.builder(
              itemCount: _todayData.length,
              itemBuilder: (context, index) {
                final item = _todayData[index];
                return CustomCard(item: item);
              },
            )
                : FutureBuilder<List<Map<String, dynamic>>>(
              future: _fetchDataForSelectedDate(_selectedDay!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CustomLoadingIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No tasks, meetings, or calls for this date.'));
                }

                final data = snapshot.data!;
                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final item = data[index];
                    return CustomCard(item: item);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
