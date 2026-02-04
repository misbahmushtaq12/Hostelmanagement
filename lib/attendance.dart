//final code
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hostelmanagementapp/common/appbar.dart';

class StudentCheckInOutScreen extends StatefulWidget {
  final String studentId;
  final String studentname;

  StudentCheckInOutScreen({required this.studentId, required this.studentname});

  @override
  _StudentCheckInOutScreenState createState() =>
      _StudentCheckInOutScreenState();
}

class _StudentCheckInOutScreenState extends State<StudentCheckInOutScreen> {
  bool _isCheckedIn = false;
  bool _isInVicinity = false;
  bool _isLoading = true;
  StreamSubscription<Position>? _positionStreamSubscription;

  // Hostel coordinates
  static const double hostelLatitude = //33.9253726; //hostel
      34.036815; // Home latitude
  static const double hostelLongitude = // 75.0200747; //hosel
      74.8156699; // Hosme longitude

  // Distance threshold in meters
  static const double distanceThreshold = 100.0; // Increased to 100 meters

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        _isLoading = false; // After 3 seconds, hide the loading indicator
      });
    });
    checkStudentStatus();
    checkLocationServicesAndPermissions();
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  Future<void> checkStudentStatus() async {
    try {
      DocumentSnapshot studentDoc = await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .get();

      if (studentDoc.exists) {
        setState(() {
          _isCheckedIn = studentDoc['status'] == 'inside';
        });
      }
    } catch (e) {
      print('Error checking student status: $e');
    }
  }

  // Check if location services are enabled and permissions are granted
  Future<void> checkLocationServicesAndPermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Location services are disabled. Please enable them in settings.')),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Location permissions are denied. Please grant location access.')),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Location permissions are permanently denied. We cannot request permissions.')),
      );
      return;
    }

    // Permissions are granted and location services enabled, start tracking
    startLocationTracking();
  }

  // Start location tracking using a stream
  void startLocationTracking() {
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 10, // Update every 10 meters
      ),
    ).listen((Position position) {
      checkStudentLocation(position);
    });
  }

  Future<void> checkStudentLocation(Position position) async {
    try {
      double distanceInMeters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        hostelLatitude,
        hostelLongitude,
      );

      setState(() {
        _isInVicinity = distanceInMeters <= distanceThreshold;
      });

      if (distanceInMeters > distanceThreshold && _isCheckedIn) {
        await checkOutStudent();
      }
    } catch (e) {
      print('Error checking student location: $e');
    }
  }

  Future<void> checkInStudent() async {
    if (!_isInVicinity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('You must be within the hostel vicinity to check in.')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .set({
        'check_in_time': FieldValue.serverTimestamp(),
        'status': 'inside',
        'name': widget.studentname,
        'check_out_time': null,
      });
      setState(() {
        _isCheckedIn = true;
      });
    } catch (e) {
      print('Error checking in student: $e');
    }
  }

  Future<void> checkOutStudent() async {
    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .update({
        'check_out_time': FieldValue.serverTimestamp(),
        'status': 'outside',
        'name': widget.studentname,
        'check_in_time': null,
      });
      setState(() {
        _isCheckedIn = false;
      });
    } catch (e) {
      print('Error checking out student: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Check In & Check Out"),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(), // Show loading indicator
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  width: double.infinity,
                  decoration: ShapeDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(0.00, -1.00),
                      end: const Alignment(0, 1),
                      colors: [
                        Color.fromARGB(255, 46, 139, 123).withOpacity(0.5),
                        const Color(0x002e8857),
                      ],
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30.r),
                        topRight: Radius.circular(30.r),
                      ),
                    ),
                  ),
                  height: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 80,
                          color: Colors.black,
                        ),
                        SizedBox(height: 20.h),
                        Text(
                          _isCheckedIn ? 'Checked In' : 'Checked Out',
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w500,
                            color: _isCheckedIn ? Colors.green : Colors.black,
                          ),
                        ),
                        SizedBox(height: 20.h),
                        ElevatedButton(
                          onPressed: _isInVicinity && !_isCheckedIn
                              ? checkInStudent
                              : null,
                          child: Text('Check In'),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                horizontal: 40.w, vertical: 15.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),
                        ElevatedButton(
                          onPressed: _isCheckedIn ? checkOutStudent : null,
                          child: Text('Check Out'),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                horizontal: 40, vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),
                        if (!_isInVicinity && !_isCheckedIn)
                          Text(
                            'You are outside the hostel vicinity',
                            style:
                                TextStyle(color: Colors.red, fontSize: 16.sp),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

//using timer
/*
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class StudentCheckInOutScreen extends StatefulWidget {
  final String studentId;
  final String studentname;

  StudentCheckInOutScreen({required this.studentId, required this.studentname});

  @override
  _StudentCheckInOutScreenState createState() =>
      _StudentCheckInOutScreenState();
}

class _StudentCheckInOutScreenState extends State<StudentCheckInOutScreen> {
  bool _isCheckedIn = false;
  bool _isInVicinity = false;
  StreamSubscription<Position>? _locationSubscription;

  // Hostel coordinates
  static const double hostelLatitude = 34.036815; // Hostel latitude
  static const double hostelLongitude = 74.8156699; // Hostel longitude

  // Distance threshold in meters
  static const double distanceThreshold =
      100.0; // Increased to 100 meters for better accuracy

  @override
  void initState() {
    super.initState();

    // checkStudentStatus();
    startLocationTracking();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }

  Future<void> checkStudentStatus() async {
    try {
      DocumentSnapshot studentDoc = await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .get();

      if (studentDoc.exists) {
        setState(() {
          _isCheckedIn = studentDoc['status'] == 'inside';
        });
      }
    } catch (e) {
      print('Error checking student status: $e');
    }
  }

  void startLocationTracking() {
    // Define the location settings
    LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Set to a small value for frequent updates
    );

    // Start listening to location changes
    _locationSubscription =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen((Position position) {
      checkStudentLocation(position); // Pass the current position
    });
  }

  Future<void> checkStudentLocation(Position position) async {
    try {
      // Log the current position to help with debugging
      print('Current Location: ${position.latitude}, ${position.longitude}');

      // Calculate the distance between current position and hostel location
      double distanceInMeters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        hostelLatitude,
        hostelLongitude,
      );

      print('Current distance from hostel: $distanceInMeters meters');

      // Update the vicinity status based on the calculated distance
      setState(() {
        _isInVicinity = distanceInMeters <= distanceThreshold;
      });

      print('Is in vicinity after location check: $_isInVicinity');

      // Automatically check the student out if they leave the vicinity while checked in
      if (distanceInMeters > distanceThreshold && _isCheckedIn) {
        await checkOutStudent();
      }
    } catch (e) {
      print('Error checking student location: $e');
    }
  }

  Future<void> checkInStudent() async {
    // Prevent check-in if the student is not in the vicinity
    if (!_isInVicinity && !_isCheckedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You must be within the hostel vicinity to check in.'),
        ),
      );
      return; // Exit if not in vicinity
    }

    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .set({
        'check_in_time': FieldValue.serverTimestamp(),
        'status': 'inside',
        'name': widget.studentname,
        'check_out_time': null,
      });
      setState(() {
        _isCheckedIn = true;
      });

      // Check location immediately after check-in to confirm vicinity
      checkStudentLocation(await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high));
    } catch (e) {
      print('Error checking in student: $e');
    }
  }

  Future<void> checkOutStudent() async {
    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .update({
        'check_out_time': FieldValue.serverTimestamp(),
        'status': 'outside',
        'name': widget.studentname,
        'check_in_time': null,
      });
      setState(() {
        _isCheckedIn = false;
      });
    } catch (e) {
      print('Error checking out student: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Check In/Out')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isCheckedIn ? 'Checked In' : 'Checked Out'),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isInVicinity && !_isCheckedIn ? checkInStudent : null,
              child: Text('Check In'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _isCheckedIn ? checkOutStudent : null,
              child: Text('Check Out'),
            ),
            if (!_isInVicinity && !_isCheckedIn)
              Text(
                'You are outside the hostel vicinity',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }
}*/
//2nd code
/*
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class StudentCheckInOutScreen extends StatefulWidget {
  final String studentId;
  final String studentname;

  StudentCheckInOutScreen({required this.studentId, required this.studentname});

  @override
  _StudentCheckInOutScreenState createState() =>
      _StudentCheckInOutScreenState();
}

class _StudentCheckInOutScreenState extends State<StudentCheckInOutScreen> {
  bool _isCheckedIn = false;
  bool _isInVicinity = false;
  Timer? _locationTimer;

  // Hostel coordinates
  static const double hostelLatitude = 34.036815; // Hostel latitude
  static const double hostelLongitude = 74.8156699; // Hostel longitude

  // Distance threshold in meters
  static const double distanceThreshold =
      100.0; // Increased to 100 meters for better accuracy

  @override
  void initState() {
    super.initState();
    checkStudentStatus();
    startLocationTracking();
    //checkStudentLocation();
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> checkStudentStatus() async {
    try {
      DocumentSnapshot studentDoc = await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .get();

      if (studentDoc.exists) {
        setState(() {
          _isCheckedIn = studentDoc['status'] == 'inside';
        });
      }
    } catch (e) {
      print('Error checking student status: $e');
    }
  }

  void startLocationTracking() {
    // Check location every 30 seconds
    _locationTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      checkStudentLocation();
    });
  }

  Future<void> checkStudentLocation() async {
    try {
      // Get the current position with best accuracy for navigation
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.bestForNavigation);

      // Log the current position to help with debugging
      print('Current Location: ${position.latitude}, ${position.longitude}');

      // Calculate the distance between current position and hostel location
      double distanceInMeters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        hostelLatitude,
        hostelLongitude,
      );

      print('Current distance from hostel: $distanceInMeters meters');

      // Update the vicinity status based on the calculated distance
      setState(() {
        _isInVicinity = distanceInMeters <= distanceThreshold;
      });

      print('Is in vicinity after location check: $_isInVicinity');

      // Automatically check the student out if they leave the vicinity while checked in
      if (distanceInMeters > distanceThreshold && _isCheckedIn) {
        await checkOutStudent();
      }
    } catch (e) {
      print('Error checking student location: $e');
    }
  }

  Future<void> checkInStudent() async {
    // Prevent check-in if the student is not in the vicinity
    if (!_isInVicinity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('You must be within the hostel vicinity to check in.')),
      );
      return; // Exit if not in vicinity
    }

    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .set({
        'check_in_time': FieldValue.serverTimestamp(),
        'status': 'inside',
        'name': widget.studentname,
        'check_out_time': null
      });
      setState(() {
        _isCheckedIn = true;
      });

      // Check location immediately after check-in to confirm vicinity
      await Future.delayed(Duration(seconds: 1)); // Short delay
      checkStudentLocation(); // Check vicinity again
    } catch (e) {
      print('Error checking in student: $e');
    }
  }

  Future<void> checkOutStudent() async {
    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .update({
        'check_out_time': FieldValue.serverTimestamp(),
        'status': 'outside',
        'name': widget.studentname,
        'check_in_time': null
      });
      setState(() {
        _isCheckedIn = false;
      });
    } catch (e) {
      print('Error checking out student: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Check In/Out')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isCheckedIn ? 'Checked In' : 'Checked Out'),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isInVicinity && !_isCheckedIn ? checkInStudent : null,
              child: Text('Check In'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _isCheckedIn ? checkOutStudent : null,
              child: Text('Check Out'),
            ),
          if (!_isInVicinity && !_isCheckedIn)
              Text(
                'You are outside the hostel vicinity',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }
}*/
//first code
/*
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class StudentCheckInOutScreen extends StatefulWidget {
  final String studentId;
  final String studentname;

  StudentCheckInOutScreen({required this.studentId, required this.studentname});

  @override
  _StudentCheckInOutScreenState createState() =>
      _StudentCheckInOutScreenState();
}

class _StudentCheckInOutScreenState extends State<StudentCheckInOutScreen> {
  bool _isCheckedIn = false;
  Timer? _locationTimer; // Timer for location tracking

  // Distance threshold in meters (e.g., 1 meter for checking in/out)
  static const double distanceThreshold = 1.0;

  @override
  void initState() {
    super.initState();
    checkStudentStatus();
    startLocationTracking();
  }

  @override
  void dispose() {
    // Cancel the timer when the widget is disposed
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> checkStudentStatus() async {
    try {
      DocumentSnapshot studentDoc = await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .get();

      if (studentDoc.exists) {
        setState(() {
          _isCheckedIn = studentDoc['status'] == 'inside';
        });

        // Safely handle the 'check_out_time' field
        var checkOutTime = studentDoc['check_out_time'];
        if (checkOutTime is Timestamp) {
          DateTime checkOutDateTime = checkOutTime.toDate();
          print('Check out time: $checkOutDateTime');
        } else {
          print('No valid check-out time available');
        }
      } else {
        print('Student document does not exist');
      }
    } catch (e) {
      print('Error checking student status: $e');
    }
  }

  void startLocationTracking() {
    _locationTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      checkStudentLocation();
    });
  }

  Future<void> checkStudentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      double distanceInMeters = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        33.87405, // Replace with your hostel's latitude
        74.89955, // Replace with your hostel's longitude
      );

      // Check if the distance exceeds the threshold
      if (distanceInMeters > distanceThreshold && _isCheckedIn) {
        await checkOutStudent();
      }
    } catch (e) {
      print('Error checking student location: $e');
    }
  }

  Future<void> checkInStudent() async {
    print('Check In button pressed');
    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .set({
        'check_in_time': FieldValue.serverTimestamp(),
        'status': 'inside',
        'name': widget.studentname,
        'check_out_time': null
      });
      print('Check In successful');
      if (mounted) {
        setState(() {
          _isCheckedIn = true;
        });
      }
    } catch (e) {
      print('Error checking in student: $e');
    }
  }

  Future<void> checkOutStudent() async {
    print('Check Out button pressed');
    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.studentId)
          .update({
        'check_out_time': FieldValue.serverTimestamp(),
        'status': 'outside',
        'name': widget.studentname,
        'check_in_time': null
      });
      print('Check Out successful');
      if (mounted) {
        setState(() {
          _isCheckedIn = false;
        });
      }
    } catch (e) {
      print('Error checking out student: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Check In/Out')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isCheckedIn ? 'Checked In' : 'Checked Out'),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isCheckedIn ? null : checkInStudent,
              child: Text('Check In'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: !_isCheckedIn ? null : checkOutStudent,
              child: Text('Check Out'),
            ),
          ],
        ),
      ),
    );
  }
}*/
