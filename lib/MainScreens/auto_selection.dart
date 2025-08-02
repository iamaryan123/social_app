import 'package:flutter/material.dart';

import '../OtherScreens/Admin/admin_auth_screen.dart';
import '../OtherScreens/Employee/employee_auth.dart';

class AuthSelectionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text('CRM Phase 2'),centerTitle: true, backgroundColor: Colors.white,),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 120,
              child: Image.asset(
                'assets/images/crm_logo_main.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 30),
            Text('Join as a admin or employee',style: TextStyle(fontSize: 23,fontWeight: FontWeight.bold),),
            SizedBox(height: 40,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [

                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AdminAuthScreen()),
                    );
                  },
                  child: Container(
                    height: 120,
                    width: 150,
                    decoration: BoxDecoration(color: Colors.white70,borderRadius: BorderRadius.circular(12),boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5), // Shadow color
                        spreadRadius: 3, // Spread radius
                        blurRadius: 7, // Blur radius
                        offset: const Offset(0, 3), // Offset (x,y)
                      ),
                    ],),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/images/admin.png',height: 40,width: 50,),
                        SizedBox(height: 8,),
                        Text('Admin',style: TextStyle(fontSize: 23,fontWeight: FontWeight.bold),),

                      ],
                    ),
                  ),
                ),
                SizedBox(width: 20,),

                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EmployeeSignupPage()),
                    );
                  },
                  child: Container(
                    height: 120,
                    width: 150,
                    decoration: BoxDecoration(color: Colors.white70,borderRadius: BorderRadius.circular(12),boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5), // Shadow color
                        spreadRadius: 3, // Spread radius
                        blurRadius: 7, // Blur radius
                        offset: const Offset(0, 3), // Offset (x,y)
                      ),
                    ],),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/images/manager.png',height: 40,width: 50,),
                        SizedBox(height: 8,),
                        Text('Employee',style: TextStyle(fontSize: 23,fontWeight: FontWeight.bold),),

                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



