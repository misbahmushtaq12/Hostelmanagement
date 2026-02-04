import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/attendance.dart';
import 'package:hostelmanagementapp/checkroomstatus.dart';
import 'package:hostelmanagementapp/common/category.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/createissue.dart';
import 'package:hostelmanagementapp/profilescreen.dart';
import 'package:hostelmanagementapp/roomavailability.dart';
import 'package:hostelmanagementapp/roomchange.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/studentactivesurveys.dart';
import 'package:hostelmanagementapp/studenteventlist.dart';
import 'package:hostelmanagementapp/viewissuestatus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final firestore = FirebaseFirestore.instance.collection('users');
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "DashBoard",
          style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w500),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 15.w),
            child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProfileScreen()),
                  );
                },
                child: Image.asset("assets/images/profile.png")),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          child: StreamBuilder(
            stream: firestore
                .doc(SessionController().userid.toString())
                .snapshots(),
            builder: (context,
                AsyncSnapshot<DocumentSnapshot<Map<String, dynamic>>>
                    snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              } else if (!snapshot.hasData || snapshot.data!.data() == null) {
                return Center(
                    child: Text(
                        "No data available ${SessionController().userid}"));
              } else if (snapshot.hasData) {
                Map<String, dynamic> map = snapshot.data!.data()!;
                return Column(
                  children: [
                    heightspacer(20),
                    Container(
                      height: 140.h,
                      width: double.maxFinite,
                      decoration: const ShapeDecoration(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                              side: BorderSide(width: 2, color: Colors.teal
                                  // Color(0xff007b3b),
                                  ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(30),
                                topRight: Radius.circular(30),
                                bottomLeft: Radius.circular(30),
                                bottomRight: Radius.circular(2),
                              )),
                          shadows: [
                            BoxShadow(
                                color: Color.fromARGB(51, 46, 51, 139),
                                blurRadius: 8,
                                offset: Offset(2, 4),
                                spreadRadius: 0)
                          ]),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 200.w,
                                    child: Text(
                                      ' ${map['firstname']} ${map['lastname']}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xff333333),
                                          fontSize: 24.sp),
                                    ),
                                  ),
                                  heightspacer(15),
                                  Text(
                                    'Block No: ${map['blocknumber']}',
                                    style: TextStyle(
                                        color: Color(0xff333333),
                                        fontSize: 15.sp),
                                  ),
                                  Text(
                                    'Room No: ${map['roomnumber']}',
                                    style: TextStyle(
                                        color: Color(0xff333333),
                                        fontSize: 15.sp),
                                  ),
                                ]),
                            widthspacer(10),
                            Column(
                              children: [
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              StudentCreateIssue()),
                                    );
                                  },
                                  child: Image.asset(
                                    "assets/images/createissue.png",
                                    height: 60.h,
                                    width: 60.w,
                                  ),
                                ),
                                Text(
                                  "Create Issue",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700),
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                    heightspacer(30),
                    Container(
                      width: double.maxFinite,
                      color: Color.fromARGB(37, 46, 89, 139),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          heightspacer(20),
                          Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              "Categories",
                              style: TextStyle(
                                  color: Color(0xff333333),
                                  fontSize: 19.sp,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                          heightspacer(15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              CategoryCard(
                                  category: 'Room\n Availability',
                                  image: "assets/images/roomavailable.jpg",
                                  ontap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              RoomAvailaibility()),
                                    );
                                  }),
                              CategoryCard(
                                  category: 'All\n Issues',
                                  image: "assets/images/allissue.png",
                                  ontap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => ViewStatus()),
                                    );
                                  }),
                              CategoryCard(
                                  category: 'Attendace\n',
                                  image: "assets/images/studentattendance.png",
                                  ontap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              StudentCheckInOutScreen(
                                                studentId: SessionController()
                                                    .userid
                                                    .toString(),
                                                studentname:
                                                    '${map['firstname']} ${map['lastname']}',
                                              )),
                                    );
                                  }),
                            ],
                          ),
                          heightspacer(20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              CategoryCard(
                                  category: 'Check\n Room Status',
                                  image: "assets/images/changestatus.jpg",
                                  ontap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              CheckStatusScreen()),
                                    );
                                  }),
                              CategoryCard(
                                  category: 'Upcoming\n Events',
                                  image: "assets/images/hostelfee.png",
                                  ontap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              StudentEventListScreen()),
                                    );
                                  }),
                              CategoryCard(
                                  category: 'Change\n Requests',
                                  image: "assets/images/changerequest.jpg",
                                  ontap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              RoomChangeRequestScreen()),
                                    );
                                  }),
                            ],
                          ),
                          Row(
                            children: [
                              CategoryCard(
                                  category: 'Active\n Feedbacks',
                                  image: "assets/images/feedback.jpg",
                                  ontap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              StudentSurveyListScreen()),
                                    );
                                  }),
                              /* CategoryCard(
                                  category: 'Emergency\n Alert',
                                  image: "assets/images/feedback.jpg",
                                  ontap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              AlertNotifications()),
                                    );
                                  }),*/
                            ],
                          ),
                          heightspacer(20),
                        ],
                      ),
                    )
                  ],
                );
              } else {
                return Center(child: Text("Something went wrong"));
              }
            },
          ),
        ),
      ),
    );
  }
}
