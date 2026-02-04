import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class CheckRoomChangeRequestScreen extends StatefulWidget {
  const CheckRoomChangeRequestScreen({super.key});

  @override
  State<CheckRoomChangeRequestScreen> createState() =>
      _CheckRoomChangeRequestScreenState();
}

class _CheckRoomChangeRequestScreenState
    extends State<CheckRoomChangeRequestScreen> {
  late Future<Map<String, dynamic>> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData(); // Initialize the Future
  }

  Future<Map<String, dynamic>> _fetchUserData() async {
    final querySnapshot =
        await FirebaseFirestore.instance.collection('changerequests').get();
    final userDataMap = <String, Map<String, dynamic>>{};

    for (var doc in querySnapshot.docs) {
      final userId = doc['id'].toString();
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (userDoc.exists) {
        userDataMap[userId] = userDoc.data() as Map<String, dynamic>;
      }
    }

    return userDataMap;
  }

  @override
  Widget build(BuildContext context) {
    final firestoreStream =
        FirebaseFirestore.instance.collection('changerequests').snapshots();

    return Scaffold(
      appBar: buildAppbar(context, "Room Change Request"),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _userDataFuture,
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (userSnapshot.hasError) {
            return Center(child: Text('Error: ${userSnapshot.error}'));
          } else if (!userSnapshot.hasData || userSnapshot.data!.isEmpty) {
            return Center(child: Text('No user data found'));
          }

          return StreamBuilder<QuerySnapshot>(
            stream: firestoreStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text('No requests found'));
              }

              return ListView.builder(
                itemCount: snapshot.data!.docs.length,
                padding: EdgeInsets.all(10),
                itemBuilder: (context, index) {
                  final requestDoc = snapshot.data!.docs[index];
                  final userId = requestDoc['id'].toString();
                  final userData = userSnapshot.data![userId] ?? {};

                  return RequestCard(
                    requestDoc: requestDoc,
                    userData: userData,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class RequestCard extends StatefulWidget {
  final QueryDocumentSnapshot<Object?> requestDoc;
  final Map<String, dynamic> userData;

  const RequestCard({
    super.key,
    required this.requestDoc,
    required this.userData,
  });

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  late String currentBlock;
  late String currentRoom;

  @override
  void initState() {
    super.initState();
    // Store current block and room in variables
    currentBlock = widget.userData['blocknumber'] ?? "Unknown";
    currentRoom = widget.userData['roomnumber'] ?? "Unknown";
  }

  @override
  Widget build(BuildContext context) {
    final requestData = widget.requestDoc.data() as Map<String, dynamic>;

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
                      Color.fromARGB(37, 46, 89, 139),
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
                        widget.userData['firstname'] ?? "Unknown",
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Username: ",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(widget.userData['username'] ?? "Unknown",
                              style: TextStyle(
                                fontSize: 14.sp,
                              )),
                        ],
                      ),
                      heightspacer(10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Current Block. :",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(widget.userData['blocknumber'] ?? "Unknown",
                              style: TextStyle(
                                fontSize: 14.sp,
                              )),
                        ],
                      ),
                      heightspacer(10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Current Room No.:",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(widget.userData['roomnumber'] ?? "Unknown",
                              style: TextStyle(
                                fontSize: 14.sp,
                              )),
                        ],
                      ),
                      heightspacer(10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Email:",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                        ],
                      ),
                      Container(
                        constraints: BoxConstraints(
                            maxWidth: 250.w), // Adjust maxWidth as needed
                        child: Text(
                          "${widget.userData['emailid'] ?? "Unknown"}",
                          style: TextStyle(fontSize: 14.sp),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      heightspacer(10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Phone Number: ",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(widget.userData['phonenumber'] ?? "Unknown",
                              style: TextStyle(
                                fontSize: 14.sp,
                              )),
                        ],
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
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold),
                              ),
                              widthspacer(9.w),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        "Block no. ",
                                      ),
                                      Text(
                                        requestData['toblocknumber'] ??
                                            "Unknown",
                                        style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.pink,
                                            fontWeight: FontWeight.w400),
                                      ),
                                    ],
                                  ),
                                  widthspacer(20),
                                  Row(
                                    children: [
                                      Text("Room no. "),
                                      Text(
                                        requestData['toroomnumber'] ??
                                            "Unknown",
                                        style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.pink,
                                            fontWeight: FontWeight.w400),
                                      ),
                                    ],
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
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                requestData['reason'] ?? "Unknown",
                                style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w200),
                              ),
                              heightspacer(20),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              if (requestData['status'] == "Unknown" &&
                                  requestData['response'] == "Unknown")
                                InkWell(
                                  onTap: () async {
                                    Navigator.pop(context);
                                    await FirebaseFirestore.instance
                                        .collection('changerequests')
                                        .doc(widget.requestDoc.id)
                                        .update({
                                      'status': 'Rejected',
                                      'response':
                                          'Your request has been Rejected',
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      width: 140.w,
                                      decoration: BoxDecoration(
                                        color: Color(0xffed6a77),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                              if (requestData['status'] == "Unknown")
                                InkWell(
                                  onTap: () async {
                                    // Navigator.pop(context);
                                    // Update the request status and response
                                    await FirebaseFirestore.instance
                                        .collection('changerequests')
                                        .doc(widget.requestDoc.id)
                                        .update({
                                      'status': 'Approved',
                                      'response':
                                          'Your request has been Approved',
                                    });

                                    // Fetch current and target block data
                                    final fromBlockDoc = await FirebaseFirestore
                                        .instance
                                        .collection('hosteldata')
                                        .where('block_number',
                                            isEqualTo:
                                                widget.userData['blocknumber'])
                                        .get();
                                    final toBlockDoc = await FirebaseFirestore
                                        .instance
                                        .collection('hosteldata')
                                        .where('block_number',
                                            isEqualTo:
                                                requestData['toblocknumber'])
                                        .get();

                                    if (fromBlockDoc.docs.isNotEmpty &&
                                        toBlockDoc.docs.isNotEmpty) {
                                      // Ensure the room capacities are integers
                                      final fromBlockData =
                                          fromBlockDoc.docs.first.data();
                                      final toBlockData =
                                          toBlockDoc.docs.first.data();
                                      final fromRoomField =
                                          'room_${widget.userData['roomnumber']}_currentcapacity';
                                      final toRoomField =
                                          'room_${requestData['toroomnumber']}_currentcapacity';

                                      // Ensure the room capacities are integers
                                      final fromCurrentCapacity =
                                          fromBlockData[fromRoomField] != null
                                              ? int.parse(
                                                  fromBlockData[fromRoomField]
                                                      .toString())
                                              : 0;
                                      // final toCurrentCapacity =
                                      toBlockData[toRoomField] != null
                                          ? int.parse(toBlockData[toRoomField]
                                              .toString())
                                          : 0;

                                      if (requestData['toroomnumber'] !=
                                          widget.userData['roomnumber']) {
                                        if (fromCurrentCapacity != 0) {
                                          await FirebaseFirestore.instance
                                              .collection('hosteldata')
                                              .doc(fromBlockDoc.docs.first.id)
                                              .update({
                                            'room_${widget.userData['roomnumber']}_currentcapacity':
                                                FieldValue.increment(-1)
                                          });
                                        }

                                        await FirebaseFirestore.instance
                                            .collection('hosteldata')
                                            .doc(toBlockDoc.docs.first.id)
                                            .update({
                                          'room_${requestData['toroomnumber']}_currentcapacity':
                                              FieldValue.increment(1)
                                        });
                                      }
                                    }

                                    // Update user data with new room and block number
                                    FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(widget.userData["id"])
                                        .update({
                                      'roomnumber': requestData['toroomnumber'],
                                      'blocknumber':
                                          requestData['toblocknumber'],
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      width: 140.w,
                                      decoration: BoxDecoration(
                                        color: Colors.teal,
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                              if (requestData['status'] == "Approved")
                                Text(
                                  "Request Approved",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              if (requestData['status'] == "Rejected")
                                Text(
                                  "Request Rejected",
                                  style: TextStyle(fontWeight: FontWeight.bold),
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
        ));
  }
}
/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class CheckRoomChangeRequestScreen extends StatefulWidget {
  const CheckRoomChangeRequestScreen({super.key});

  @override
  State<CheckRoomChangeRequestScreen> createState() =>
      _CheckRoomChangeRequestScreenState();
}

class _CheckRoomChangeRequestScreenState
    extends State<CheckRoomChangeRequestScreen> {
  late Future<Map<String, dynamic>> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData(); // Initialize the Future
  }

  Future<Map<String, dynamic>> _fetchUserData() async {
    final querySnapshot =
        await FirebaseFirestore.instance.collection('changerequests').get();
    final userDataMap = <String, Map<String, dynamic>>{};

    for (var doc in querySnapshot.docs) {
      final userId = doc['id'].toString();
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (userDoc.exists) {
        userDataMap[userId] = userDoc.data() as Map<String, dynamic>;
      }
    }

    return userDataMap;
  }

  @override
  Widget build(BuildContext context) {
    final firestoreStream =
        FirebaseFirestore.instance.collection('changerequests').snapshots();

    return Scaffold(
      appBar: buildAppbar(context, "Room Change Request"),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _userDataFuture,
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (userSnapshot.hasError) {
            return Center(child: Text('Error: ${userSnapshot.error}'));
          } else if (!userSnapshot.hasData || userSnapshot.data!.isEmpty) {
            return Center(child: Text('No user data found'));
          }

          return StreamBuilder<QuerySnapshot>(
            stream: firestoreStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(child: Text('No requests found'));
              }

              return ListView.builder(
                itemCount: snapshot.data!.docs.length,
                padding: EdgeInsets.all(10),
                itemBuilder: (context, index) {
                  final requestDoc = snapshot.data!.docs[index];
                  final userId = requestDoc['id'].toString();
                  final userData = userSnapshot.data![userId] ?? {};

                  return RequestCard(
                    requestDoc: requestDoc,
                    userData: userData,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class RequestCard extends StatefulWidget {
  final QueryDocumentSnapshot<Object?> requestDoc;
  final Map<String, dynamic> userData;

  const RequestCard({
    super.key,
    required this.requestDoc,
    required this.userData,
  });

  @override
  State<RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<RequestCard> {
  @override
  Widget build(BuildContext context) {
    final requestData = widget.requestDoc.data() as Map<String, dynamic>;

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
                        widget.userData['firstname'] ?? "Unknown",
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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Username: ",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(widget.userData['username'] ?? "Unknown",
                              style: TextStyle(
                                fontSize: 14.sp,
                              )),
                        ],
                      ),
                      heightspacer(10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Current Block. :",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(widget.userData['blocknumber'] ?? "Unknown",
                              style: TextStyle(
                                fontSize: 14.sp,
                              )),
                        ],
                      ),
                      heightspacer(10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Current Room No.:",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(widget.userData['roomnumber'] ?? "Unknown",
                              style: TextStyle(
                                fontSize: 14.sp,
                              )),
                        ],
                      ),
                      heightspacer(10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Email:",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Container(
                            constraints: BoxConstraints(
                                maxWidth: 214.w), // Adjust maxWidth as needed
                            child: Text(
                              "${widget.userData['emailid'] ?? "Unknown"}",
                              style: TextStyle(fontSize: 14.sp),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      heightspacer(10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Phone Number: ",
                            style: TextStyle(
                                fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 5.w),
                          Text(widget.userData['phonenumber'] ?? "Unknown",
                              style: TextStyle(
                                fontSize: 14.sp,
                              )),
                        ],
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
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold),
                              ),
                              widthspacer(9.w),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        "Block no. ",
                                      ),
                                      Text(
                                        requestData['toblocknumber'] ??
                                            "Unknown",
                                        style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.pink,
                                            fontWeight: FontWeight.w400),
                                      ),
                                    ],
                                  ),
                                  widthspacer(20),
                                  Row(
                                    children: [
                                      Text("Room no. "),
                                      Text(
                                        requestData['toroomnumber'] ??
                                            "Unknown",
                                        style: TextStyle(
                                            fontSize: 14.sp,
                                            color: Colors.pink,
                                            fontWeight: FontWeight.w400),
                                      ),
                                    ],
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
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                requestData['reason'] ?? "Unknown",
                                style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w200),
                              ),
                              heightspacer(20),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              if (requestData['status'] == "Unknown" &&
                                  requestData['response'] == "Unknown")
                                InkWell(
                                  onTap: () async {
                                    Navigator.pop(context);
                                    await FirebaseFirestore.instance
                                        .collection('changerequests')
                                        .doc(widget.requestDoc.id)
                                        .update({
                                      'status': 'Rejected',
                                      'response':
                                          'Your request has been Rejected',
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      width: 140.w,
                                      decoration: BoxDecoration(
                                        color: Color(0xffed6a77),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                              if (requestData['status'] == "Unknown")
                                InkWell(
                                  onTap: () async {
                                    Navigator.pop(context);
                                    // Update the request status and response
                                    await FirebaseFirestore.instance
                                        .collection('changerequests')
                                        .doc(widget.requestDoc.id)
                                        .update({
                                      'status': 'Approved',
                                      'response':
                                          'Your request has been Approved',
                                    });

                                    // Fetch current and target block data
                                    final fromBlockDoc = await FirebaseFirestore
                                        .instance
                                        .collection('hosteldata')
                                        .where('block_number',
                                            isEqualTo:
                                                widget.userData['blocknumber'])
                                        .get();
                                    final toBlockDoc = await FirebaseFirestore
                                        .instance
                                        .collection('hosteldata')
                                        .where('block_number',
                                            isEqualTo:
                                                requestData['toblocknumber'])
                                        .get();

                                    if (fromBlockDoc.docs.isNotEmpty &&
                                        toBlockDoc.docs.isNotEmpty) {
                                      final fromBlockData =
                                          fromBlockDoc.docs.first.data();
                                      final toBlockData =
                                          toBlockDoc.docs.first.data();
                                      final fromRoomField =
                                          'room_${widget.userData['roomnumber']}_currentcapacity';
                                      final toRoomField =
                                          'room_${requestData['toroomnumber']}_currentcapacity';

                                      // Ensure the room capacities are integers
                                      final fromCurrentCapacity =
                                          fromBlockData[fromRoomField] != null
                                              ? int.parse(
                                                  fromBlockData[fromRoomField]
                                                      .toString())
                                              : 0;
                                      final toCurrentCapacity =
                                          toBlockData[toRoomField] != null
                                              ? int.parse(
                                                  toBlockData[toRoomField]
                                                      .toString())
                                              : 0;

                                      if (requestData['toroomnumber'] !=
                                          widget.userData['roomnumber']) {
                                        await FirebaseFirestore.instance
                                            .collection('hosteldata')
                                            .doc(fromBlockDoc.docs.first.id)
                                            .update({
                                          'room_${widget.userData['roomnumber']}_currentcapacity':
                                              (fromCurrentCapacity - 1)
                                                  .toString(),
                                        });

                                        await FirebaseFirestore.instance
                                            .collection('hosteldata')
                                            .doc(toBlockDoc.docs.first.id)
                                            .update({
                                          'room_${requestData['toroomnumber']}_currentcapacity':
                                              (toCurrentCapacity + 1)
                                                  .toString(),
                                        });
                                      }
                                    }

                                    // Update user data with new room and block number
                                    FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(widget.userData["id"])
                                        .update({
                                      'roomnumber': requestData['toroomnumber'],
                                      'blocknumber':
                                          requestData['toblocknumber'],
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      width: 140.w,
                                      decoration: BoxDecoration(
                                        color: Color(0xff2ecc71),
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                              if (requestData['status'] == "Approved")
                                Text(
                                  "Request Approved",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              if (requestData['status'] == "Rejected")
                                Text(
                                  "Request Rejected",
                                  style: TextStyle(fontWeight: FontWeight.bold),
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
        ));
  }
}
*/