import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';

class CheckStatusScreen extends StatefulWidget {
  const CheckStatusScreen({super.key});

  @override
  State<CheckStatusScreen> createState() => _CheckStatusScreenState();
}

class _CheckStatusScreenState extends State<CheckStatusScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, " Room Request Status"),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('changerequests')
            .where('id', isEqualTo: SessionController().userid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No requests found"));
          }

          var requests = snapshot.data!.docs;

          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              var request = requests[index];
              return ViewCard(
                  request:
                      request as QueryDocumentSnapshot<Map<String, dynamic>>);
            },
          );
        },
      ),
    );
  }
}

class ViewCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> request;

  const ViewCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final requestData = request.data();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heightspacer(20),
            Container(
              decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.00, -1.00),
                  end: const Alignment(0, 1),
                  colors: [
                    Color.fromARGB(255, 46, 139, 123).withOpacity(0.5),
                    const Color(0x002e8857)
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heightspacer(20),
                      Image.asset(
                        "assets/images/staffprofile.jpg",
                        height: 70.h,
                        width: 70.w,
                      ),
                      heightspacer(10),
                    ],
                  ),
                  widthspacer(20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heightspacer(10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Response:",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(
                                width: 8.0), // Space between label and value
                            Expanded(
                              child: Text(
                                '${requestData['response'] ?? 'No Response'}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                                overflow:
                                    TextOverflow.visible, // Display full text
                              ),
                            ),
                          ],
                        ),
                        heightspacer(10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Shift to Block no.:",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(
                                width: 8.0), // Space between label and value
                            Expanded(
                              child: Text(
                                '${requestData['toblocknumber'] ?? 'No data'}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                                overflow:
                                    TextOverflow.visible, // Display full text
                              ),
                            ),
                          ],
                        ),
                        heightspacer(10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Shift to Room no.:",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(
                                width: 8.0), // Space between label and value
                            Expanded(
                              child: Text(
                                '${requestData['toroomnumber'] ?? 'No data'}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                                overflow:
                                    TextOverflow.visible, // Display full text
                              ),
                            ),
                          ],
                        ),
                        heightspacer(10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Status:",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(
                                width: 8.0), // Space between label and value
                            Expanded(
                              child: Text(
                                '${requestData['status'] ?? 'Unknown'}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                                overflow:
                                    TextOverflow.visible, // Display full text
                              ),
                            ),
                          ],
                        ),
                        heightspacer(10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Reason:",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(
                                width: 8.0), // Space between label and value
                            Expanded(
                              child: Text(
                                '${requestData['reason'] ?? 'No reason'}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                                overflow:
                                    TextOverflow.visible, // Display full text
                              ),
                            ),
                          ],
                        ),
                        heightspacer(10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (requestData['status'] == "Pending")
                              InkWell(
                                onTap: () {
                                  FirebaseFirestore.instance
                                      .collection('changerequests')
                                      .doc(request.id)
                                      .delete();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    width: 100.w,
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Delete",
                                          style: TextStyle(
                                              fontSize: 16.sp,
                                              color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            else if (requestData['status'] == "Approved")
                              Text(
                                "Request Approved",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal),
                              )
                            else if (requestData['status'] == "Rejected")
                              Text(
                                "Request Declined",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red),
                              )
                            else
                              Text(
                                "Pending",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey),
                              ),
                          ],
                        )
                      ],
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
}
