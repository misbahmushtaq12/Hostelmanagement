import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class StudentCreateIssue extends StatefulWidget {
  const StudentCreateIssue({super.key});

  @override
  State<StudentCreateIssue> createState() => _StudentCreateIssueState();
}

class _StudentCreateIssueState extends State<StudentCreateIssue> {
  static final _issueformkey = GlobalKey<FormState>();
  final firestoreissue = FirebaseFirestore.instance.collection('createissue');
  final auth = FirebaseAuth.instance;
  bool loading = false;
  final firestore = FirebaseFirestore.instance.collection('users');

  String? selectedissue;
  TextEditingController comment = TextEditingController();
  List<String> issues = [
    "Bathroom",
    "Bedroom",
    "Water",
    "Furniture",
    "Kitchen",
    "Ragging"
  ];

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Create Issue"),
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
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.data() == null) {
                  return Center(
                      child: Text(
                          "No data available ${SessionController().userid}"));
                } else if (snapshot.hasData) {
                  Map<String, dynamic> map = snapshot.data!.data()!;
                  return Form(
                    key: _issueformkey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heightspacer(15),
                        Text("Room Number"),
                        heightspacer(15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.maxFinite,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xff2e8b57)),
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              '${map['roomnumber']}',
                              style: TextStyle(fontSize: 17.sp),
                            ),
                          ),
                        ),
                        heightspacer(15),
                        Text("Block Number"),
                        heightspacer(15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.maxFinite,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xff2e8b57)),
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              "${map['blocknumber']}",
                              style: TextStyle(fontSize: 17.sp),
                            ),
                          ),
                        ),
                        heightspacer(15),
                        Text("Your Email id"),
                        heightspacer(15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.maxFinite,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xff2e8b57)),
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              "${map['emailid']}",
                              style: TextStyle(fontSize: 17.sp),
                            ),
                          ),
                        ),
                        heightspacer(15),
                        Text("Phone Number"),
                        heightspacer(15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.maxFinite,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xff2e8b57)),
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              "${map['phonenumber']}",
                              style: TextStyle(fontSize: 17.sp),
                            ),
                          ),
                        ),
                        heightspacer(15),
                        Text("Issue You Are Facing"),
                        heightspacer(15),
                        Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            width: double.maxFinite,
                            decoration: ShapeDecoration(
                              shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      width: 1, color: Color(0xff2e8b57)),
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: DropdownButton(
                                underline: const SizedBox(),
                                isExpanded: true,
                                value: selectedissue,
                                onChanged: (String? newvalue) {
                                  setState(() {
                                    selectedissue = newvalue;
                                  });
                                },
                                items: issues.map((String issue) {
                                  return DropdownMenuItem(
                                      value: issue, child: Text(issue));
                                }).toList(),
                              ),
                            )),
                        heightspacer(15),
                        Text("Comment"),
                        heightspacer(15),
                        CustomTextField(
                            controller: comment,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return "Comment is required";
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                    color: Color(0xffd1d8ff)))),
                        heightspacer(40),
                        Custombutton(
                          buttonText: "Submit",
                          onTap: () async {
                            if (_issueformkey.currentState!.validate()) {
                              setState(() {
                                loading = true;
                              });

                              try {
                                DocumentSnapshot<Map<String, dynamic>> userDoc =
                                    await firestore
                                        .doc(SessionController().userid)
                                        .get();
                                Map<String, dynamic>? userData = userDoc.data();
                                // Add issue to Firestore
                                DocumentReference docRef =
                                    await firestoreissue.add({
                                  "firstname": userData?['firstname'],
                                  "username": userData?['username'],
                                  "emailid": userData?['emailid'],
                                  "phonenumber": userData?['phonenumber'],
                                  'issue': selectedissue,
                                  "id": SessionController().userid,
                                  "comment": comment.text.toString(),
                                  "status": 'Pending',
                                  "response": 'U/A',
                                });

                                // Save document ID to the document
                                await docRef.update({
                                  'docId': docRef.id, // Save the document ID
                                });

                                utilss().toastmessage(
                                    "Issue submitted successfully");
                                setState(() {
                                  loading = false;
                                });
                                Navigator.pop(context);
                              } catch (error) {
                                utilss()
                                    .toastmessage("Error: ${error.toString()}");
                                setState(() {
                                  loading = false;
                                });
                              }
                            }
                          },
                        ),
                        heightspacer(10)
                      ],
                    ),
                  );
                } else {
                  return Center(child: Text("Something went wrong"));
                }
              }),
        ),
      ),
    );
  }
}

/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class StudentCreateIssue extends StatefulWidget {
  const StudentCreateIssue({super.key});

  @override
  State<StudentCreateIssue> createState() => _StudentCreateIssueState();
}

class _StudentCreateIssueState extends State<StudentCreateIssue> {
  static final _formkey = GlobalKey<FormState>();
  final firestoreissue = FirebaseFirestore.instance.collection('createissue');
  final auth = FirebaseAuth.instance;
  bool loading = false;
  final firestore = FirebaseFirestore.instance.collection('users');

  String? selectedissue;
  TextEditingController comment = TextEditingController();
  List<String> issues = [
    "Bathroom",
    "Bedroom",
    "Water",
    "Furniture",
    "Kitchen"
  ];
  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Create Issue"),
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
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.data() == null) {
                  return Center(
                      child: Text(
                          "No data available ${SessionController().userid}"));
                } else if (snapshot.hasData) {
                  Map<String, dynamic> map = snapshot.data!.data()!;
                  return Form(
                    key: _formkey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heightspacer(15),
                        Text(
                          "Room Number",
                        ),
                        heightspacer(15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.maxFinite,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xff2e8b57)),
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              '${map['roomnumber']}',
                              style: TextStyle(fontSize: 17.sp),
                            ),
                          ),
                        ),
                        heightspacer(15),
                        Text(
                          "Block Number",
                        ),
                        heightspacer(15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.maxFinite,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xff2e8b57)),
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              "${map['blocknumber']}",
                              style: TextStyle(fontSize: 17.sp),
                            ),
                          ),
                        ),
                        heightspacer(15),
                        Text(
                          "Your Email id",
                        ),
                        heightspacer(15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.maxFinite,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xff2e8b57)),
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              "${map['emailid']}",
                              style: TextStyle(fontSize: 17.sp),
                            ),
                          ),
                        ),
                        heightspacer(15),
                        Text(
                          "Phone Number",
                        ),
                        heightspacer(15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          width: double.maxFinite,
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                                side: const BorderSide(
                                    width: 1, color: Color(0xff2e8b57)),
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 10.0),
                            child: Text(
                              "${map['phonenumber']}",
                              style: TextStyle(fontSize: 17.sp),
                            ),
                          ),
                        ),
                        heightspacer(15),
                        Text(
                          "issue You are facing",
                        ),
                        heightspacer(15),
                        Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w),
                            width: double.maxFinite,
                            decoration: ShapeDecoration(
                              shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                      width: 1, color: Color(0xff2e8b57)),
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: DropdownButton(
                                underline: const SizedBox(),
                                isExpanded: true,
                                value: selectedissue,
                                onChanged: (String? newvalue) {
                                  setState(() {
                                    selectedissue = newvalue;
                                  });
                                },
                                items: issues.map((String issue) {
                                  return DropdownMenuItem(
                                      value: issue, child: Text(issue));
                                }).toList(),
                              ),
                            )),
                        heightspacer(15),
                        Text(
                          "Comment",
                        ),
                        heightspacer(15),
                        CustomTextField(
                            controller: comment,
                            validator: (value) {
                              if (value!.isEmpty) {
                                return "Comment is required";
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                    color: Color(0xffd1d8ff)))),
                        heightspacer(40),
                        Custombutton(
                            buttonText: "Submit",
                            onTap: () {
                              if (_formkey.currentState!.validate()) {
                                setState(() {
                                  loading = true;
                                });
                                firestoreissue
                                    .doc(SessionController().userid)
                                    .set({
                                  'issue': selectedissue,
                                  "id": SessionController().userid,
                                  "comment": comment.text.toString(),
                                  "status": 'Pending'
                                }).then((value) {
                                  utilss().toastmessage("issue sent");
                                }).onError((error, stacktrace) {
                                  utilss().toastmessage(error.toString());
                                });
                                Navigator.pop(context);
                              }
                            }),
                        heightspacer(10)
                      ],
                    ),
                  );
                } else {
                  return Center(child: Text("Something went wrong"));
                }
              }),
        ),
      ),
    );
  }
}*/
