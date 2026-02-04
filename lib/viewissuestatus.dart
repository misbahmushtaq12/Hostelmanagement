import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';

class ViewStatus extends StatefulWidget {
  const ViewStatus({super.key});

  @override
  State<ViewStatus> createState() => _ViewStatusState();
}

class _ViewStatusState extends State<ViewStatus> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "My Issues"),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('createissue')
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
            return Center(child: Text("No issues found"));
          }

          var issues = snapshot.data!.docs;

          return ListView.builder(
            itemCount: issues.length,
            itemBuilder: (context, index) {
              var issue = issues[index];
              return ViewCard(
                  issue: issue as QueryDocumentSnapshot<Map<String, dynamic>>);
            },
          );
        },
      ),
    );
  }
}

class ViewCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> issue;

  const ViewCard({super.key, required this.issue});

  @override
  Widget build(BuildContext context) {
    final issueData = issue.data();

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
                gradient: const LinearGradient(
                  begin: Alignment(0.00, -1.00),
                  end: Alignment(0, 1),
                  colors: [
                    Color.fromARGB(255, 173, 211, 214),
                    Color.fromARGB(0, 46, 130, 136)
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
                      Padding(
                        padding: const EdgeInsets.only(left: 5.0),
                        child: Text(
                          "Issue: ${issueData['issue'] ?? 'Not Available'}",
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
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
                                '${issueData['response'] ?? 'No Response'}',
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
                                '${issueData['status'] ?? 'Unknown'}',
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
                              "Comment:",
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(
                                width: 8.0), // Space between label and value
                            Expanded(
                              child: Text(
                                '${issueData['comment'] ?? 'No comments'}',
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
                            if (issueData['status'] != "Resolved")

                              /* if (issueData['status'] == "Pending" ||
                                issueData['status'] == "Under Consideration")*/
                              InkWell(
                                onTap: () {
                                  FirebaseFirestore.instance
                                      .collection('createissue')
                                      .doc(issue.id)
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
                            else
                              Text(
                                "Issue Resolved",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                          ],
                        ),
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
