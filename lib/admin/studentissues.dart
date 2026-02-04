import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';

class IssueScreen extends StatefulWidget {
  const IssueScreen({super.key});

  @override
  State<IssueScreen> createState() => _IssueScreenState();
}

class _IssueScreenState extends State<IssueScreen> {
  late Stream<QuerySnapshot<Map<String, dynamic>>> _issueStream;

  @override
  void initState() {
    super.initState();
    // Initialize the stream
    _issueStream =
        FirebaseFirestore.instance.collection('createissue').snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Student Issues"),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _issueStream,
        builder: (BuildContext context,
            AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No issues found"));
          }

          final issues = snapshot.data!.docs;

          return ListView.builder(
            itemCount: issues.length,
            padding: EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final issueData = issues[index].data();
              final issueId = issues[index].id;

              return IssueCard(issueData: issueData, issueId: issueId);
            },
          );
        },
      ),
    );
  }
}

class IssueCard extends StatelessWidget {
  final Map<String, dynamic> issueData;
  final String issueId;

  const IssueCard({
    required this.issueData,
    required this.issueId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(issueData['id'])
          .get(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              elevation: 5,
              child: ListTile(
                leading: CircularProgressIndicator(),
                title: Text("Loading user data..."),
              ),
            ),
          );
        }

        if (!userSnapshot.hasData) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              elevation: 5,
              child: ListTile(
                title: Text("User not found"),
              ),
            ),
          );
        }

        final userData =
            userSnapshot.data?.data() as Map<String, dynamic>? ?? {};

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Card(
            elevation: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundImage:
                            AssetImage("assets/images/staffprofile.jpg"),
                      ),
                      SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(userData['firstname'] ?? "Unknown",
                              style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 5),
                          Text(
                              "Room No.: ${userData['roomnumber'] ?? "Unknown"}",
                              style: TextStyle(fontSize: 14.sp)),
                          SizedBox(height: 5),
                          Container(
                            width: 270,
                            child: Text(
                                "Email: ${userData['emailid'] ?? "Unknown"}",
                                style: TextStyle(fontSize: 14.sp)),
                          ),
                          SizedBox(height: 5),
                          Text(
                              "Phone Number: ${userData['phonenumber'] ?? "Unknown"}",
                              style: TextStyle(fontSize: 14.sp)),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Issue: ${issueData['issue'] ?? "Unknown"}",
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Student Comment: ${issueData['comment'] ?? "No comment"}",
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
                Divider(),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (issueData['status'] == "Pending" &&
                          issueData['response'] == "U/A")
                        ElevatedButton(
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('createissue')
                                .doc(issueId)
                                .update({
                              'status': 'Under Consideration',
                              'response':
                                  'Your issue has been looked at by the admin and will be shortly resolved.',
                            });
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue),
                          child: Text("Acknowledge"),
                        ),
                      SizedBox(width: 10),
                      if (issueData['status'] != "Resolved")
                        ElevatedButton(
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('createissue')
                                .doc(issueId)
                                .update({
                              'status': 'Resolved',
                              'response': 'Your issue has been resolved.',
                            });
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                          child: Text("Resolve"),
                        ),
                      if (issueData['status'] == "Resolved")
                        Text(
                          "Issue Resolved",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/*import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class IssueScreen extends StatefulWidget {
  const IssueScreen({super.key});

  @override
  State<IssueScreen> createState() => _IssueScreenState();
}

class _IssueScreenState extends State<IssueScreen> {
  late Stream<List<Map<String, dynamic>>> _issueStream;

  @override
  void initState() {
    super.initState();
    _issueStream = fetchIssueDataStream();
  }

  Stream<List<Map<String, dynamic>>> fetchIssueDataStream() async* {
    // Create a stream for issues
    final issueStream =
        FirebaseFirestore.instance.collection('createissue').snapshots();

    // Listen to issue updates
    await for (final issueSnapshot in issueStream) {
      List<Map<String, dynamic>> issueDataList = [];

      for (var issueDoc in issueSnapshot.docs) {
        DocumentSnapshot userSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(issueDoc['id'])
            .get();

        if (userSnapshot.exists) {
          issueDataList.add({
            'issue': issueDoc.data(),
            'user': userSnapshot.data(),
            'issueId': issueDoc.id, // Include the issue document ID
          });
        }
      }
      yield issueDataList;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Student Issues"),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _issueStream,
        builder: (BuildContext context,
            AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No issues found"));
          }

          final issueDataList = snapshot.data!;

          return ListView.builder(
            itemCount: issueDataList.length,
            padding: EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final issueData =
                  issueDataList[index]['issue'] as Map<String, dynamic>;
              final userData =
                  issueDataList[index]['user'] as Map<String, dynamic>;
              final issueId = issueDataList[index]['issueId'] as String;

              return IssueCard(
                issueData: issueData,
                userData: userData,
                issueId: issueId, // Pass the issue document ID to the IssueCard
              );
            },
          );
        },
      ),
    );
  }
}

class IssueCard extends StatelessWidget {
  final Map<String, dynamic> issueData;
  final Map<String, dynamic> userData;
  final String issueId; // Receive the issue document ID

  const IssueCard({
    required this.issueData,
    required this.userData,
    required this.issueId, // Add the issue document ID as a required parameter
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            heightspacer(20),
            Container(
              decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromARGB(37, 46, 89, 139),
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
              child: Row(
                children: [
                  Column(
                    children: [
                      heightspacer(20),
                      Image.asset(
                        "assets/images/staffprofile.jpg",
                        height: 70.h,
                        width: 70.w,
                      ),
                      heightspacer(10),
                      Text(
                        userData['firstname'] ?? "Unknown",
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                  widthspacer(20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heightspacer(10),
                      Text(
                        "Username: ${userData['username'] ?? "Unknown"}",
                        style: TextStyle(fontSize: 14.sp),
                      ),
                      heightspacer(10),
                      Text(
                        "Room No.: ${userData['roomnumber'] ?? "Unknown"}",
                        style: TextStyle(fontSize: 14.sp),
                      ),
                      heightspacer(10),
                      Container(
                        constraints: BoxConstraints(
                            maxWidth: 250.w), // Adjust maxWidth as needed
                        child: Text(
                          "Email: ${userData['emailid'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      heightspacer(10),
                      Text(
                        "Phone Number: ${userData['phonenumber'] ?? "Unknown"}",
                        style: TextStyle(fontSize: 14.sp),
                      ),
                      heightspacer(10),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              height: 200.h,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Issue:",
                                style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w300),
                              ),
                              SizedBox(width: 5.w),
                              Expanded(
                                child: Text(
                                  issueData['issue'] ?? "Unknown",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w200),
                                ),
                              ),
                            ],
                          ),
                          heightspacer(12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Student Comment:",
                                style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w300),
                              ),
                              SizedBox(width: 5.w),
                              Expanded(
                                child: Text(
                                  issueData['comment'] ?? "No comment",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w200),
                                ),
                              ),
                            ],
                          ),
                          heightspacer(20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (issueData['status'] == "Pending" &&
                                  issueData['response'] == "U/A")
                                InkWell(
                                  onTap: () async {
                                    await FirebaseFirestore.instance
                                        .collection('createissue')
                                        .doc(
                                            issueId) // Use the issue document ID here
                                        .update({
                                      'status': 'Under Consideration',
                                      'response':
                                          'Your issue has been looked at by the admin and will be shortly resolved.',
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      width: 140.w,
                                      decoration: BoxDecoration(
                                        color: Colors.blue,
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Acknowledge",
                                            style: TextStyle(
                                                fontSize: 16.sp,
                                                color: Colors.white),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              widthspacer(5.w),
                              if (issueData['status'] == "Pending" ||
                                  issueData['status'] == "Under Consideration")
                                InkWell(
                                  onTap: () async {
                                    await FirebaseFirestore.instance
                                        .collection('createissue')
                                        .doc(
                                            issueId) // Use the issue document ID here
                                        .update({
                                      'status': 'Resolved',
                                      'response':
                                          'Your issue has been resolved.',
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      width: 140.w,
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Resolve",
                                            style: TextStyle(
                                                fontSize: 16.sp,
                                                color: Colors.white),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              if (issueData['status'] == "Resolved")
                                Text(
                                  "Issue Resolved",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} */

/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class IssueScreen extends StatefulWidget {
  const IssueScreen({super.key});

  @override
  State<IssueScreen> createState() => _IssueScreenState();
}

class _IssueScreenState extends State<IssueScreen> {
  @override
  Widget build(BuildContext context) {
    final firestoreStream =
        FirebaseFirestore.instance.collection('createissue').snapshots();

    return Scaffold(
      appBar: buildAppbar(context, "Student Issues"),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No issues found"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            padding: EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final issueDoc = snapshot.data!.docs[index];
              return IssueCard(
                  issueDoc: issueDoc,
                  userId: snapshot.data!.docs[index]['id']
                      .toString()); // Ensure currentUserId is a non-nullable String
            },
          );
        },
      ),
    );
  }
}

class IssueCard extends StatelessWidget {
  final QueryDocumentSnapshot<Object?> issueDoc;
  final String userId;

  const IssueCard({
    required this.issueDoc,
    required this.userId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final issueData = issueDoc.data() as Map<String, dynamic>;

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (userSnapshot.hasError) {
          return Center(child: Text("Error: ${userSnapshot.error}"));
        }
        if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
          return Center(child: Text("User data not found for userId: $userId"));
        }

        final userData = userSnapshot.data!.data() as Map<String, dynamic>;

        return SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              heightspacer(20),
              Container(
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xff2e8b57).withOpacity(0.5),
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
                child: Row(
                  children: [
                    Column(
                      children: [
                        heightspacer(20),
                        Image.asset(
                          "assets/images/staffprofile.jpg",
                          height: 70.h,
                          width: 70.w,
                        ),
                        heightspacer(10),
                        Text(
                          userData['firstname'] ?? "Unknown",
                          style: TextStyle(
                              fontSize: 16.sp, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                    widthspacer(20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heightspacer(10),
                        Text(
                          "Username: ${userData['username'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        heightspacer(10),
                        Text(
                          "Room No.: ${userData['roomnumber'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        heightspacer(10),
                        Text(
                          "Email: ${userData['emailid'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        heightspacer(10),
                        Text(
                          "Phone Number: ${userData['phonenumber'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        heightspacer(10),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                height: 200.h,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Issue:",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w300),
                                ),
                                SizedBox(width: 5.w),
                                Expanded(
                                  child: Text(
                                    issueData['issue'] ?? "Unknown",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w200),
                                  ),
                                ),
                              ],
                            ),
                            heightspacer(12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Student Comment:",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w300),
                                ),
                                SizedBox(width: 5.w),
                                Expanded(
                                  child: Text(
                                    issueData['comment'] ?? "No comment",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w200),
                                  ),
                                ),
                              ],
                            ),
                            heightspacer(20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (issueData['status'] == "Pending" &&
                                    issueData['response'] == "U/A")
                                  InkWell(
                                    onTap: () async {
                                      await FirebaseFirestore.instance
                                          .collection('createissue')
                                          .doc(issueDoc.id)
                                          .update({
                                        'status': 'Under Consideration',
                                        'response':
                                            'Your issue has been looked at by the admin and will be shortly resolved.',
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 8),
                                        width: 140.w,
                                        decoration: BoxDecoration(
                                          color: Colors.blue,
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Respond",
                                              style: TextStyle(
                                                  fontSize: 16.sp,
                                                  color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                widthspacer(5.w),
                                if (issueData['status'] == "Pending" ||
                                    issueData['status'] ==
                                        "Under Consideration")
                                  InkWell(
                                    onTap: () async {
                                      await FirebaseFirestore.instance
                                          .collection('createissue')
                                          .doc(issueDoc.id)
                                          .update({
                                        'status': 'Resolved',
                                        'response':
                                            'Your issue has been resolved.',
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 8),
                                        width: 140.w,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Resolve",
                                              style: TextStyle(
                                                  fontSize: 16.sp,
                                                  color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                if (issueData['status'] == "Resolved")
                                  Text(
                                    "Issue Resolved",
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
*/


/*
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class IssueScreen extends StatefulWidget {
  const IssueScreen({super.key});

  @override
  State<IssueScreen> createState() => _IssueScreenState();
}

class _IssueScreenState extends State<IssueScreen> {
  @override
  Widget build(BuildContext context) {
    final firestoreStream =
        FirebaseFirestore.instance.collection('createissue').snapshots();

    return Scaffold(
      appBar: buildAppbar(context, "Student Issues"),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No issues found"));
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            padding: EdgeInsets.all(10),
            itemBuilder: (context, index) {
              final issueDoc = snapshot.data!.docs[index];
              return IssueCard(
                  issueDoc: issueDoc,
                  userId: snapshot.data!.docs[index]['id']
                      .toString()); // Ensure currentUserId is a non-nullable String
            },
          );
        },
      ),
    );
  }
}

class IssueCard extends StatelessWidget {
  final QueryDocumentSnapshot<Object?> issueDoc;
  final String userId;

  const IssueCard({
    required this.issueDoc,
    required this.userId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final issueData = issueDoc.data() as Map<String, dynamic>;

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (userSnapshot.hasError) {
          return Center(child: Text("Error: ${userSnapshot.error}"));
        }
        if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
          return Center(child: Text("User data not found for userId: $userId"));
        }

        final userData = userSnapshot.data!.data() as Map<String, dynamic>;

        return SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              heightspacer(20),
              Container(
                decoration: ShapeDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xff2e8b57).withOpacity(0.5),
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
                child: Row(
                  children: [
                    Column(
                      children: [
                        heightspacer(20),
                        Image.asset(
                          "assets/images/staffprofile.jpg",
                          height: 70.h,
                          width: 70.w,
                        ),
                        heightspacer(10),
                        Text(
                          userData['firstname'] ?? "Unknown",
                          style: TextStyle(
                              fontSize: 16.sp, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                    widthspacer(20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heightspacer(10),
                        Text(
                          "Username: ${userData['username'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        heightspacer(10),
                        Text(
                          "Room No.: ${userData['roomnumber'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        heightspacer(10),
                        Text(
                          "Email: ${userData['emailid'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        heightspacer(10),
                        Text(
                          "Phone Number: ${userData['phonenumber'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                        ),
                        heightspacer(10),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                height: 200.h,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Issue:",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w300),
                                ),
                                SizedBox(width: 5.w),
                                Expanded(
                                  child: Text(
                                    issueData['issue'] ?? "Unknown",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w200),
                                  ),
                                ),
                              ],
                            ),
                            heightspacer(12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Student Comment:",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w300),
                                ),
                                SizedBox(width: 5.w),
                                Expanded(
                                  child: Text(
                                    issueData['comment'] ?? "No comment",
                                    style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w200),
                                  ),
                                ),
                              ],
                            ),
                            heightspacer(20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (issueData['response'] == "U/A")
                                  InkWell(
                                    onTap: () {
                                      FirebaseFirestore.instance
                                          .collection('createissue')
                                          .doc(issueDoc.id)
                                          .update({
                                        'status': 'Under Consideration',
                                        'response':
                                            'Your issue has been looked at by the admin and will be shortly resolved.',
                                      });
                                      Navigator.of(context).pop();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 8),
                                        width: 140.w,
                                        decoration: BoxDecoration(
                                          color: Colors.blue,
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Respond",
                                              style: TextStyle(
                                                  fontSize: 16.sp,
                                                  color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                widthspacer(5.w),
                                if (issueData['status'] == "Pending")
                                  InkWell(
                                    onTap: () {
                                      FirebaseFirestore.instance
                                          .collection('createissue')
                                          .doc(issueDoc.id)
                                          .update({
                                        'status': 'Resolved',
                                        'response':
                                            'Your issue has been resolved.',
                                      });
                                      // Navigator.of(context).pop();
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 8),
                                        width: 140.w,
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Resolve",
                                              style: TextStyle(
                                                  fontSize: 16.sp,
                                                  color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    "Issue Resolved",
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
*/