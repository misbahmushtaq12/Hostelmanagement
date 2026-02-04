import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class StaffDisplayScreen extends StatefulWidget {
  const StaffDisplayScreen({super.key});

  @override
  State<StaffDisplayScreen> createState() => _StaffDisplayScreenState();
}

class _StaffDisplayScreenState extends State<StaffDisplayScreen> {
  final firestoreStream =
      FirebaseFirestore.instance.collection('staff').snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Staffs"),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: StreamBuilder<QuerySnapshot>(
          stream: firestoreStream,
          builder:
              (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text("No data available"));
            }
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                childAspectRatio: 2.5 / 1.2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16,
              ),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                var staff = snapshot.data!.docs[index];
                final profileUrl = staff['profile'] as String?;
                final firstName = staff['firstname'] ?? '';
                final firstLetter = firstName.isNotEmpty ? firstName[0] : '';

                return Container(
                  decoration: const ShapeDecoration(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                        bottomLeft: Radius.circular(30),
                      ),
                      side: BorderSide(width: 2, color: Colors.teal),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(8.sp),
                                  child: Container(
                                    width: 80.w,
                                    height: 80.h,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.teal,
                                    ),
                                    child: ClipOval(
                                      child: profileUrl != null
                                          ? Image.network(
                                              profileUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                print(
                                                    'Error loading profile image: $error');
                                                return Center(
                                                  child: Text(
                                                    firstLetter.toUpperCase(),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 24,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                );
                                              },
                                            )
                                          : Center(
                                              child: Text(
                                                firstLetter.toUpperCase(),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 24,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                                heightspacer(5),
                                Text(
                                  staff['jobrole'].toString(),
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            widthspacer(10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  heightspacer(10),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Name:",
                                        style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500),
                                      ),
                                      SizedBox(width: 5.w),
                                      Text(staff['firstname'].toString(),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                          )),
                                    ],
                                  ),
                                  heightspacer(8),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          "LastName:",
                                          style: TextStyle(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                      Text(staff['lastname'].toString(),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                          )),
                                    ],
                                  ),
                                  heightspacer(8),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Email:",
                                        style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500),
                                      ),
                                      SizedBox(width: 5.w),
                                      Flexible(
                                        child: Text(staff['emailid'].toString(),
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                            )),
                                      ),
                                    ],
                                  ),
                                  heightspacer(8),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Contact:",
                                        style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500),
                                      ),
                                      SizedBox(width: 5.w),
                                      Text(staff['phonenumber'].toString(),
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                          )),
                                    ],
                                  ),
                                  heightspacer(8),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      /*InkWell(
                        onTap: () {
                          // Handle delete action
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 8),
                            width: 320.w,
                            decoration: BoxDecoration(
                              color: const Color(0xffec6977),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Delete",
                                  style: TextStyle(
                                      fontSize: 16.sp, color: Colors.white),
                                )
                              ],
                            ),
                          ),
                        ),
                      )*/
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
