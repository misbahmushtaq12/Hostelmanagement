import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:intl/intl.dart'; // Import the intl package

class AdminAttendanceScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Attendance"),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'student') // Filter for role = 'student'
            .snapshots(),
        builder: (context, userSnapshot) {
          if (userSnapshot.hasData) {
            var users = userSnapshot.data!.docs;

            return StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('students').snapshots(),
              builder: (context, studentSnapshot) {
                if (studentSnapshot.hasData) {
                  var students = studentSnapshot.data!.docs;

                  // Create a map for quick lookup of checked-in/checked-out students
                  Map<String, Map<String, dynamic>> studentMap = {
                    for (var student in students)
                      student.id: student.data() as Map<String, dynamic>
                  };

                  // Create a list to hold the combined student data
                  List<Map<String, dynamic>> combinedList = [];

                  for (var user in users) {
                    var uid = user.id;
                    if (studentMap.containsKey(uid)) {
                      // If the user exists in the students collection, add their data
                      combinedList.add({
                        'name': user['firstname'],
                        'blocknumber': user['blocknumber'],
                        'roomnumber': user['roomnumber'],
                        'phonenumber': user['phonenumber'],
                        'check_in_time': studentMap[uid]?['check_in_time'],
                        'check_out_time': studentMap[uid]?['check_out_time'],
                        'status': studentMap[uid]?['status'] ?? 'No Activity',
                      });
                    } else {
                      // If the user does not exist in the students collection, set their status
                      combinedList.add({
                        'name': user['firstname'],
                        'blocknumber': user['blocknumber'],
                        'roomnumber': user['roomnumber'],
                        'phonenumber': user['phonenumber'],
                        'check_in_time': null,
                        'check_out_time': null,
                        'status': 'No Activity',
                      });
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ListView.separated(
                      itemCount: combinedList.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        var student = combinedList[index];

                        // Format check-in and check-out times to Indian format (hh:mm:ss)
                        var checkInTime = student['check_in_time'] != null
                            ? DateFormat('hh:mm:ss a')
                                .format(student['check_in_time'].toDate())
                            : 'N/A';

                        var checkOutTime = student['check_out_time'] != null
                            ? DateFormat('hh:mm:ss a')
                                .format(student['check_out_time'].toDate())
                            : 'N/A';

                        return Card(
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.teal.shade100, Colors.white],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.all(16),
                              title: Text(
                                student['name'],
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'Phone: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        student['phonenumber'] ?? 'N/A',
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        'Block Number: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        student['blocknumber'],
                                      ),
                                    ],
                                  ),
                                  heightspacer(2),
                                  Row(
                                    children: [
                                      Text(
                                        'Room Number: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        student['roomnumber'],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'Check-in: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(checkInTime),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        'Check-out: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(checkOutTime),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'Status: ',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
                                      ),
                                      Text(
                                        '${student['status']}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: student['status'] == 'outside'
                                              ? Colors.red
                                              : student['status'] ==
                                                      'No Activity'
                                                  ? Colors.purple
                                                  : Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Icon(
                                student['status'] == 'outside'
                                    ? Icons.directions_run
                                    : student['status'] == 'No Activity'
                                        ? Icons.help_outline
                                        : Icons.check,
                                color: student['status'] == 'outside'
                                    ? Colors.red
                                    : student['status'] == 'No Activity'
                                        ? Colors.purple
                                        : Colors.green,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                } else {
                  return Center(child: CircularProgressIndicator());
                }
              },
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}

/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class AdminAttendanceScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Attendance"),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'student') // Filter for role = 'student'
            .snapshots(),
        builder: (context, userSnapshot) {
          if (userSnapshot.hasData) {
            var users = userSnapshot.data!.docs;

            return StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('students').snapshots(),
              builder: (context, studentSnapshot) {
                if (studentSnapshot.hasData) {
                  var students = studentSnapshot.data!.docs;

                  // Create a map for quick lookup of checked-in/checked-out students
                  Map<String, Map<String, dynamic>> studentMap = {
                    for (var student in students)
                      student.id: student.data() as Map<String, dynamic>
                  };

                  // Create a list to hold the combined student data
                  List<Map<String, dynamic>> combinedList = [];

                  for (var user in users) {
                    var uid = user.id;
                    if (studentMap.containsKey(uid)) {
                      // If the user exists in the students collection, add their data
                      combinedList.add({
                        'name': user['firstname'],
                        'blocknumber': user['blocknumber'],
                        'roomnumber': user['roomnumber'],
                        'phonenumber': user[
                            'phonenumber'], // Include phone number from users collection
                        'check_in_time': studentMap[uid]?['check_in_time'],
                        'check_out_time': studentMap[uid]?['check_out_time'],
                        'status': studentMap[uid]?['status'] ?? 'No Activity',
                      });
                    } else {
                      // If the user does not exist in the students collection, set their status
                      combinedList.add({
                        'name': user['firstname'],
                        'blocknumber': user['blocknumber'],
                        'roomnumber': user['roomnumber'],
                        'phonenumber': user[
                            'phonenumber'], // Include phone number from users collection
                        'check_in_time': null,
                        'check_out_time': null,
                        'status': 'No Activity',
                      });
                    }
                  }

                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ListView.separated(
                      itemCount: combinedList.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        var student = combinedList[index];
                        return Card(
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.teal.shade100, Colors.white],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.all(16),
                              title: Text(
                                student['name'],
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'Phone: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        student['phonenumber'] ?? 'N/A',
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        'Block Number: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        student['blocknumber'],
                                      ),
                                    ],
                                  ),
                                  heightspacer(2),
                                  Row(
                                    children: [
                                      Text(
                                        'Room Number: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        student['roomnumber'],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'Check-in: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        '${student['check_in_time'] != null ? student['check_in_time']?.toDate().toString() : 'N/A'}',
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        'Check-out: ',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        '${student['check_out_time'] != null ? student['check_out_time']?.toDate().toString() : 'N/A'}',
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'Status: ',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
                                      ),
                                      Text(
                                        '${student['status']}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: student['status'] == 'outside'
                                              ? Colors.red
                                              : Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: Icon(
                                student['status'] == 'outside'
                                    ? Icons.directions_run
                                    : Icons.check,
                                color: student['status'] == 'outside'
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                } else {
                  return Center(child: CircularProgressIndicator());
                }
              },
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}*/
/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/common/appbar.dart';

class AdminAttendanceScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Attendance"),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('students').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            var students = snapshot.data!.docs;
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView.separated(
                itemCount: students.length,
                separatorBuilder: (context, index) => SizedBox(height: 10),
                itemBuilder: (context, index) {
                  var student = students[index];
                  return Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.teal.shade100, Colors.white],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.all(16),
                        title: Text(
                          student['name'],
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  'Check-in: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '${student['check_in_time']?.toDate().toString() ?? 'N/A'}',
                                )
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  'Check-out: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                    "${student['check_out_time']?.toDate().toString() ?? 'N/A'}")
                              ],
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  'Status: ',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black),
                                ),
                                Text(
                                  '${student['status']}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: student['status'] == 'outside'
                                        ? Colors.red
                                        : Colors.green,
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                        trailing: Icon(
                          student['status'] == 'outside'
                              ? Icons.directions_run
                              : Icons.check,
                          color: student['status'] == 'outside'
                              ? Colors.red
                              : Colors.green,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}*/