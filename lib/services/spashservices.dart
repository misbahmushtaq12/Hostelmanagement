import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/admin/admindashboard.dart';
import 'package:hostelmanagementapp/homescreen.dart';
import 'package:hostelmanagementapp/loginoption.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';

class SplashServices {
  void islogin(BuildContext context) async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;

    if (user != null) {
      SessionController().userid = user.uid.toString();

      // Fetch the user role from Firestore
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      String userRole = userDoc['role'];

      if (userRole == 'staff') {
        Timer(
          const Duration(seconds: 5),
          () => Navigator.push(
              context, MaterialPageRoute(builder: (context) => Adminhome())),
        );
      } else {
        if (userRole == "student") {
          Timer(
            const Duration(seconds: 5),
            () => Navigator.push(
                context, MaterialPageRoute(builder: (context) => HomeScreen())),
          );
        }
      }
    } else {
      Timer(
        const Duration(seconds: 3),
        () => Navigator.push(
            context, MaterialPageRoute(builder: (context) => OptionAvail())),
      );
    }
  }
}


/*import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/homescreen.dart';
import 'package:hostelmanagementapp/loginoption.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';

class SplashServices {
  void islogin(BuildContext context) {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user != null) {
      SessionController().userid = user.uid.toString();
      Timer(
          const Duration(seconds: 5),
          () => Navigator.push(
              context, MaterialPageRoute(builder: (context) => HomeScreen())));
    } else {
      Timer(
          const Duration(seconds: 3),
          () => Navigator.push(
              context, MaterialPageRoute(builder: (context) => OptionAvail())));
    }
  }
}*/
