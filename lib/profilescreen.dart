import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/loginoption.dart';
import 'package:hostelmanagementapp/profilecontroller.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final firestore = FirebaseFirestore.instance.collection('users');
  final auth = FirebaseAuth.instance;

  final picker = ImagePicker();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          elevation: 0,
          leading: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          backgroundColor: Colors.teal,
          title: Text(
            "Profile ",
            style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: InkWell(
                onTap: () {
                  auth.signOut().then((value) {
                    SessionController().userid = '';
                    Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (context) => OptionAvail()));
                  }).onError((error, StackTrace) {
                    utilss().toastmessage(error.toString());
                  });
                },
                child: Icon(
                  Icons.logout,
                  color: Colors.white,
                ),
              ),
            )
          ],
        ),
        body: ChangeNotifierProvider(
          create: (_) => ProfileController(),
          child: Consumer<ProfileController>(
            builder: (context, provider, child) {
              return SafeArea(
                child: SingleChildScrollView(
                  child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      child:
                          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                        stream: firestore
                            .doc(SessionController().userid.toString())
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text("Error: ${snapshot.error}"));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.data() == null) {
                            return Center(child: Text("No data available"));
                          } else if (snapshot.hasData) {
                            Map<String, dynamic> map = snapshot.data!.data()!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                heightspacer(20),
                                Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 10.h),
                                      child: Center(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.black, width: 5),
                                          ),
                                          height: 130.h,
                                          width: 130.w,
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(100.r),
                                            child: provider.image == null
                                                ? map['profile']
                                                        .toString()
                                                        .isEmpty
                                                    ? const Icon(
                                                        Icons.person_outlined,
                                                        size: 35,
                                                      )
                                                    : Image.network(
                                                        map['profile']
                                                            .toString(),
                                                        fit: BoxFit.cover,
                                                      )
                                                : Stack(
                                                    children: [
                                                      Image.file(
                                                        File(provider
                                                                .image!.path)
                                                            .absolute,
                                                      ),
                                                      const Center(
                                                        child:
                                                            CircularProgressIndicator(),
                                                      ),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        provider.pickImage(context);
                                      },
                                      child: const CircleAvatar(
                                        backgroundColor: Colors.teal,
                                        child: Icon(
                                          size: 16,
                                          color: Colors.white,
                                          Icons.add,
                                        ),
                                      ),
                                    ),
                                    if (map['profile'].toString().isNotEmpty)
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: PopupMenuButton<String>(
                                          icon: const Icon(
                                            Icons.more_vert,
                                            color: Colors.black,
                                          ),
                                          onSelected: (value) {
                                            if (value == 'remove') {
                                              provider
                                                  .deleteProfileImage(context);
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            const PopupMenuItem<String>(
                                              value: 'remove',
                                              child: Text(
                                                'Remove Profile Picture',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                heightspacer(10),
                                Text(
                                  ' ${map['firstname']} ${map['lastname']}',
                                  style: TextStyle(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                heightspacer(30),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        width: double.maxFinite,
                                        decoration: ShapeDecoration(
                                          shape: RoundedRectangleBorder(
                                            side: const BorderSide(
                                              width: 1,
                                              color: Colors.teal,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 10.0),
                                          child: Text(
                                            'Room No.- ${map['roomnumber']}',
                                            style: TextStyle(fontSize: 17.sp),
                                          ),
                                        ),
                                      ),
                                    ),
                                    widthspacer(30),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        width: double.maxFinite,
                                        decoration: ShapeDecoration(
                                          shape: RoundedRectangleBorder(
                                            side: const BorderSide(
                                                width: 1, color: Colors.teal),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 10.0),
                                          child: Text(
                                            'Block No.- ${map['blocknumber']}',
                                            style: TextStyle(fontSize: 17.sp),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                heightspacer(20),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  width: double.maxFinite,
                                  decoration: ShapeDecoration(
                                    shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                            width: 1, color: Colors.teal),
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 10.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.email, color: Colors.teal),
                                        SizedBox(width: 10),
                                        Text(
                                          map['emailid'],
                                          style: TextStyle(fontSize: 17.sp),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                heightspacer(20),
                                GestureDetector(
                                  onTap: () {
                                    provider.showUserNameDialogalert(
                                        context, map['username']);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    width: double.maxFinite,
                                    decoration: ShapeDecoration(
                                      shape: RoundedRectangleBorder(
                                          side: const BorderSide(
                                              width: 1, color: Colors.teal),
                                          borderRadius:
                                              BorderRadius.circular(14)),
                                    ),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(left: 10.0),
                                      child: Row(
                                        children: [
                                          Icon(Icons.person,
                                              color: Colors.teal),
                                          SizedBox(width: 10),
                                          Text(
                                            map['username'],
                                            style: TextStyle(fontSize: 17.sp),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                heightspacer(20),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  width: double.maxFinite,
                                  decoration: ShapeDecoration(
                                    shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                            width: 1, color: Colors.teal),
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 10.0),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.phone_android_outlined,
                                            color: Colors.teal),
                                        SizedBox(width: 10),
                                        Text(
                                          map['phonenumber'],
                                          style: TextStyle(fontSize: 17.sp),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                heightspacer(20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          provider.showUserNameDialogalert1(
                                              context, map['firstname']);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          width: double.maxFinite,
                                          decoration: ShapeDecoration(
                                            shape: RoundedRectangleBorder(
                                                side: const BorderSide(
                                                    width: 1,
                                                    color: Colors.teal),
                                                borderRadius:
                                                    BorderRadius.circular(14)),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10.0),
                                            child: Text(
                                              map['firstname'],
                                              style: TextStyle(fontSize: 17.sp),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    widthspacer(20),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          provider.showUserNameDialogalert2(
                                              context, map['lastname']);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          width: double.maxFinite,
                                          decoration: ShapeDecoration(
                                            shape: RoundedRectangleBorder(
                                                side: const BorderSide(
                                                    width: 1,
                                                    color: Colors.teal),
                                                borderRadius:
                                                    BorderRadius.circular(14)),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10.0),
                                            child: Text(
                                              map['lastname'],
                                              style: TextStyle(fontSize: 17.sp),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                heightspacer(30),
                              ],
                            );
                          } else {
                            return const Center(
                                child: Text("Something went wrong"));
                          }
                        },
                      )),
                ),
              );
            },
          ),
        ));
  }
}

                          

/*import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/loginoption.dart';
import 'package:hostelmanagementapp/profilecontroller.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final firestore = FirebaseFirestore.instance.collection('users');
  final auth = FirebaseAuth.instance;

  final picker = ImagePicker();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          elevation: 0,
          leading: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          backgroundColor: Colors.green,
          title: Text(
            "Profile ",
            style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: InkWell(
                onTap: () {
                  auth.signOut().then((value) {
                    SessionController().userid = '';
                    Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (context) => OptionAvail()));
                  }).onError((error, StackTrace) {
                    utilss().toastmessage(error.toString());
                  });
                },
                child: Icon(
                  Icons.logout,
                  color: Colors.white,
                ),
              ),
            )
          ],
        ),
        body: ChangeNotifierProvider(
          create: (_) => ProfileController(),
          child: Consumer<ProfileController>(
            builder: (context, provider, child) {
              return SafeArea(
                child: SingleChildScrollView(
                  child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      child: StreamBuilder(
                        stream: firestore
                            .doc(SessionController().userid.toString())
                            .snapshots(),
                        builder: (context,
                            AsyncSnapshot<
                                    DocumentSnapshot<Map<String, dynamic>>>
                                snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text("Error: ${snapshot.error}"));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.data() == null) {
                            return Center(
                                child: Text(
                                    "No data available ${SessionController().userid}"));
                          } else if (snapshot.hasData) {
                            Map<String, dynamic> map = snapshot.data!.data()!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                heightspacer(20),
                                Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 10.h),
                                      child: Center(
                                        child: Container(
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: Colors.black,
                                                    width: 5)),
                                            height: 130.h,
                                            width: 130.w,
                                            child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        100.r),
                                                child: provider.image == null
                                                    ? map['profile']
                                                                .toString() ==
                                                            ""
                                                        ? const Icon(
                                                            Icons
                                                                .person_outlined,
                                                            size: 35,
                                                          )
                                                        : Image(
                                                            fit: BoxFit.cover,
                                                            image: NetworkImage(
                                                                map['profile']
                                                                    .toString()))
                                                    : Stack(
                                                        children: [
                                                          Image.file(File(
                                                                  provider
                                                                      .image!
                                                                      .path)
                                                              .absolute),
                                                          const Center(
                                                            child:
                                                                CircularProgressIndicator(),
                                                          )
                                                        ],
                                                      ))),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        provider.pickImage(context);
                                      },
                                      child: const CircleAvatar(
                                        backgroundColor: Colors.green,
                                        child: Icon(
                                            size: 16,
                                            color: Colors.white,
                                            Icons.add),
                                      ),
                                    )
                                  ],
                                ),
                                heightspacer(10),
                                Text(
                                  ' ${map['firstname']} ${map['lastname']}',
                                  style: TextStyle(
                                      fontSize: 24.sp,
                                      fontWeight: FontWeight.w700),
                                ),
                                heightspacer(30),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        width: double.maxFinite,
                                        decoration: ShapeDecoration(
                                          shape: RoundedRectangleBorder(
                                              side: const BorderSide(
                                                  width: 1,
                                                  color: Color(0xff2e8b57)),
                                              borderRadius:
                                                  BorderRadius.circular(14)),
                                        ),
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 10.0),
                                          child: Text(
                                            'Room No.- ${map['roomnumber']}',
                                            style: TextStyle(fontSize: 17.sp),
                                          ),
                                        ),
                                      ),
                                    ),
                                    widthspacer(30),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        width: double.maxFinite,
                                        decoration: ShapeDecoration(
                                          shape: RoundedRectangleBorder(
                                              side: const BorderSide(
                                                  width: 1,
                                                  color: Color(0xff2e8b57)),
                                              borderRadius:
                                                  BorderRadius.circular(14)),
                                        ),
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(left: 10.0),
                                          child: Text(
                                            'Block No.- ${map['blocknumber']}',
                                            style: TextStyle(fontSize: 17.sp),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                heightspacer(20),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  width: double.maxFinite,
                                  decoration: ShapeDecoration(
                                    shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                            width: 1, color: Color(0xff2e8b57)),
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 10.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.email, color: Colors.green),
                                        SizedBox(width: 10),
                                        Text(
                                          map['emailid'],
                                          style: TextStyle(fontSize: 17.sp),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                heightspacer(20),
                                GestureDetector(
                                  onTap: () {
                                    provider.showUserNameDialogalert(
                                        context, map['username']);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    width: double.maxFinite,
                                    decoration: ShapeDecoration(
                                      shape: RoundedRectangleBorder(
                                          side: const BorderSide(
                                              width: 1,
                                              color: Color(0xff2e8b57)),
                                          borderRadius:
                                              BorderRadius.circular(14)),
                                    ),
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(left: 10.0),
                                      child: Row(
                                        children: [
                                          Icon(Icons.person,
                                              color: Colors.green),
                                          SizedBox(width: 10),
                                          Text(
                                            map['username'],
                                            style: TextStyle(fontSize: 17.sp),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                heightspacer(20),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  width: double.maxFinite,
                                  decoration: ShapeDecoration(
                                    shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                            width: 1, color: Color(0xff2e8b57)),
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 10.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.phone_android_outlined,
                                            color: Colors.green),
                                        SizedBox(width: 10),
                                        Text(
                                          map['phonenumber'],
                                          style: TextStyle(fontSize: 17.sp),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                heightspacer(20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          provider.showUserNameDialogalert1(
                                              context, map['firstname']);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          width: double.maxFinite,
                                          decoration: ShapeDecoration(
                                            shape: RoundedRectangleBorder(
                                                side: const BorderSide(
                                                    width: 1,
                                                    color: Color(0xff2e8b57)),
                                                borderRadius:
                                                    BorderRadius.circular(14)),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10.0),
                                            child: Text(
                                              map['firstname'],
                                              style: TextStyle(fontSize: 17.sp),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    widthspacer(20),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          provider.showUserNameDialogalert2(
                                              context, map['lastname']);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          width: double.maxFinite,
                                          decoration: ShapeDecoration(
                                            shape: RoundedRectangleBorder(
                                                side: const BorderSide(
                                                    width: 1,
                                                    color: Color(0xff2e8b57)),
                                                borderRadius:
                                                    BorderRadius.circular(14)),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10.0),
                                            child: Text(
                                              map['lastname'],
                                              style: TextStyle(fontSize: 17.sp),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                heightspacer(30),
                                Custombutton(buttonText: "Save", onTap: () {})
                              ],
                            );
                          } else {
                            return Center(child: Text("Something went wrong"));
                          }
                        },
                      )),
                ),
              );
            },
          ),
        ));
  }
}*/
