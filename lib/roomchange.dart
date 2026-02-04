import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class RoomChangeRequestScreen extends StatefulWidget {
  const RoomChangeRequestScreen({super.key});

  @override
  State<RoomChangeRequestScreen> createState() =>
      _RoomChangeRequestScreenState();
}

class _RoomChangeRequestScreenState extends State<RoomChangeRequestScreen> {
  final firestorechange =
      FirebaseFirestore.instance.collection('changerequests');
  final firestoreusers = FirebaseFirestore.instance.collection('users');
  static final _rooomchangeformkey = GlobalKey<FormState>();
  TextEditingController blocknumber = TextEditingController();
  TextEditingController roomnumber = TextEditingController();
  TextEditingController reason = TextEditingController();
  @override
  void dispose() {
    blocknumber.dispose();
    roomnumber.dispose();
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Room Change Request"),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          child: Form(
            key: _rooomchangeformkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heightspacer(20),
                Text(
                  "Shift to Block No.",
                ),
                SizedBox(
                  width: 100.w,
                  child: CustomTextField(
                    controller: blocknumber,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Block Number is required';
                      }
                      return null;
                    },
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  ),
                ),
                heightspacer(15),
                Text(
                  "Shift to Room No.",
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(
                  width: 100.w,
                  child: CustomTextField(
                    controller: roomnumber,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Room Name is required';
                      }
                      return null;
                    },
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  ),
                ),
                heightspacer(15),
                Text(
                  "Reason for change",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: reason,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'reason is Required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: 'Enter your Reason ',
                ),
                heightspacer(15),
                heightspacer(40),
                Custombutton(
                    buttonText: "Send Request",
                    onTap: () async {
                      if (_rooomchangeformkey.currentState!.validate()) {
                        DocumentSnapshot<Map<String, dynamic>> userDoc =
                            await firestoreusers
                                .doc(SessionController().userid)
                                .get();
                        Map<String, dynamic>? userData = userDoc.data();
                        if (userDoc.exists) {
                          firestorechange.doc(SessionController().userid).set({
                            'toblocknumber': blocknumber.text.toString(),
                            "id": SessionController().userid,
                            "toroomnumber": roomnumber.text.toString(),
                            "reason": reason.text.toString(),
                            "username": userData?['username'],
                            "emailid": userData?['emailid'],
                            "phonenumber": userData?['phonenumber'],
                            "roomnumber": userData?['roomnumber'],
                            "blocknumber": userData?['blocknumber'],
                            "firstname": userData?['firstname'],
                            "status": "Unknown",
                            "response": "Unknown"
                          }).then((value) {
                            utilss().toastmessage("Request sent");
                            Navigator.pop(context);
                          }).onError((error, stacktrace) {
                            utilss().toastmessage(error.toString());
                          });
                        }
                      }
                    })
              ],
            ),
          ),
        ),
      ),
    );
  }
}
/*import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class RoomChangeRequestScreen extends StatefulWidget {
  const RoomChangeRequestScreen({super.key});

  @override
  State<RoomChangeRequestScreen> createState() =>
      _RoomChangeRequestScreenState();
}

class _RoomChangeRequestScreenState extends State<RoomChangeRequestScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "My Room Change Request",
          style: TextStyle(
            fontSize: 22.0.sp, 
            fontWeight: FontWeight.bold, 
            color: Colors.black, 
          ),
        ),
     
      ),
      body: ListView.builder(
          itemCount: 2,
          padding: EdgeInsets.all(10),
          itemBuilder: (context, index) {
            return RequestCard();
          }),
    );
  }
}

class RequestCard extends StatelessWidget {
  const RequestCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.maxFinite,
      child: Column(
        children: [
          heightspacer(20),
          Container(
            decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0.00, -1.00),
                  end: const Alignment(0, 1),
                  colors: [
                    const Color(0xff2e8b57).withOpacity(0.5),
                    const Color(0x002e8857)
                  ],
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30.r),
                    topRight: Radius.circular(30.r),
                  ),
                )),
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
                      "Misbah Mushtaq",
                      style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.w400),
                    )
                  ],
                ),
                widthspacer(20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heightspacer(10),
                    Text(
                      "Username:Banku",
                      style: TextStyle(
                        fontSize: 14.sp,
                      ),
                    ),
                    heightspacer(10),
                    Text(
                      "Current Block. :B",
                      style: TextStyle(
                        fontSize: 14.sp,
                      ),
                    ),
                    heightspacer(10),
                    Text(
                      "Current Room: 201",
                      style: TextStyle(
                        fontSize: 14.sp,
                      ),
                    ),
                    heightspacer(10),
                    Text(
                      "Email:Banku12@gmail.com",
                      style: TextStyle(
                        fontSize: 14.sp,
                      ),
                    ),
                    heightspacer(10),
                    Text(
                      "Phone Number :9697822522",
                      style: TextStyle(
                        fontSize: 14.sp,
                      ),
                    ),
                    heightspacer(10),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.maxFinite,
            height: 150.h,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.maxFinite,
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "Asked For:",
                              style: TextStyle(
                                  fontSize: 16.sp, fontWeight: FontWeight.w300),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Block : A",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      color: Colors.pink,
                                      fontWeight: FontWeight.w200),
                                ),
                                widthspacer(20),
                                Text(
                                  "Room No : 102 ",
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      color: Colors.pink,
                                      fontWeight: FontWeight.w200),
                                ),
                              ],
                            ),
                          ],
                        ),
                        heightspacer(12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Reason :",
                              style: TextStyle(
                                  fontSize: 16.sp, fontWeight: FontWeight.w300),
                            ),
                            Text(
                              "'Tap Leakage'",
                              style: TextStyle(
                                  fontSize: 16.sp, fontWeight: FontWeight.w200),
                            ),
                            heightspacer(20),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            InkWell(
                              onTap: () {},
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  width: 140.w,
                                  decoration: BoxDecoration(
                                    color: Color(0xffed6a77),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Reject",
                                        style: TextStyle(
                                            fontSize: 16.sp,
                                            color: Colors.white),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {},
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 8),
                                  width: 140.w,
                                  decoration: BoxDecoration(
                                    color: Color(0xff2ecc71),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Approve",
                                        style: TextStyle(
                                            fontSize: 16.sp,
                                            color: Colors.white),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
*/