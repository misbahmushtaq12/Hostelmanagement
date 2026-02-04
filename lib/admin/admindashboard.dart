import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/admin/admineventlist.dart';
import 'package:hostelmanagementapp/admin/adminogdata.dart';
import 'package:hostelmanagementapp/admin/adminprofile.dart';
import 'package:hostelmanagementapp/admin/adminroomchange.dart';
import 'package:hostelmanagementapp/admin/adminsurveylist.dart';
import 'package:hostelmanagementapp/admin/allhosteler.dart';
import 'package:hostelmanagementapp/admin/checkattendance.dart';
import 'package:hostelmanagementapp/admin/createstaff.dart';
import 'package:hostelmanagementapp/admin/staffdisplay.dart';
import 'package:hostelmanagementapp/admin/studentissues.dart';
import 'package:hostelmanagementapp/common/category.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/roomavailability.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';

class Adminhome extends StatefulWidget {
  const Adminhome({super.key});

  @override
  State<Adminhome> createState() => _AdminhomeState();
}

class _AdminhomeState extends State<Adminhome> {
  final firestore = FirebaseFirestore.instance.collection('staff');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Dashboard",
          style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.w500),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 15.w),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const adminprofile()),
                );
              },
              child: Image.asset("assets/images/profile.png"),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: firestore
                .doc(SessionController().userid.toString())
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              } else if (!snapshot.hasData || snapshot.data?.data() == null) {
                return Center(
                    child: Text(
                        "No data available ${SessionController().userid}"));
              } else {
                Map<String, dynamic> map = snapshot.data!.data()!;
                return Column(
                  children: [
                    heightspacer(20),
                    Container(
                      height: 170.h,
                      width: double.infinity,
                      decoration: const ShapeDecoration(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(width: 2, color: Colors.teal
                              // Color(0xff007b3b)
                              ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30),
                            topRight: Radius.circular(30),
                            bottomLeft: Radius.circular(30),
                            bottomRight: Radius.circular(2),
                          ),
                        ),
                        shadows: [
                          BoxShadow(
                            color: Color.fromARGB(51, 46, 51, 139),
                            blurRadius: 8,
                            offset: Offset(2, 4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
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
                                      fontSize: 24.sp,
                                    ),
                                  ),
                                ),
                                heightspacer(15),
                              ],
                            ),
                            widthspacer(10),
                            Column(
                              children: [
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              AdminAttendanceScreen()),
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(40.r),
                                    child: Container(
                                      height: 80.h,
                                      width: 80.h,
                                      color: Colors.blue,
                                      child: Image.asset(
                                        "assets/images/adminattendance.png",
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    "    Check \nAttendance",
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    heightspacer(30),
                    Container(
                      width: double.infinity,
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
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          heightspacer(15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              CategoryCard(
                                category: 'Manage     \n  Rooms',
                                image: "assets/images/manageroom.jpg",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => Ogdata()),
                                  );
                                },
                              ),
                              CategoryCard(
                                category: 'Student\n Issues',
                                image: "assets/images/allissue.png",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => IssueScreen()),
                                  );
                                },
                              ),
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
                            ],
                          ),
                          heightspacer(20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              CategoryCard(
                                category: 'Create\n Staff',
                                image: "assets/images/createstaff.png",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            CreateStaffScreen()),
                                  );
                                },
                              ),
                              CategoryCard(
                                category: 'Event\n List ',
                                image: "assets/images/hostelfee.png",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            EventListScreen()),
                                  );
                                },
                              ),
                              CategoryCard(
                                category: 'Room\nChange\n Requests',
                                image: "assets/images/changerequest.jpg",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            CheckRoomChangeRequestScreen()),
                                  );
                                },
                              ),
                            ],
                          ),
                          heightspacer(20),
                          Row(
                            children: [
                              CategoryCard(
                                category: 'All \n Hosteler',
                                image: "assets/images/hostelers.png",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => Allhosteler()),
                                  );
                                },
                              ),
                              widthspacer(10),
                              CategoryCard(
                                category: 'Active \n Surveys',
                                image: "assets/images/survey.jpg",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            SurveyListScreen()),
                                  );
                                },
                              ),
                              /* CategoryCard(
                                category: 'Emergency \n Alert ',
                                image: "assets/images/survey.jpg",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            SurveyListScreen()),
                                  );
                                },
                              ),*/
                              widthspacer(10),
                              CategoryCard(
                                category: 'Staff\n Members',
                                image: "assets/images/staffmember.png",
                                ontap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            StaffDisplayScreen()),
                                  );
                                },
                              ),
                            ],
                          ),
                          heightspacer(20),
                        ],
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
