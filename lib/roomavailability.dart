import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class RoomAvailaibility extends StatefulWidget {
  const RoomAvailaibility({super.key});

  @override
  State<RoomAvailaibility> createState() => _RoomAvailaibilityState();
}

class _RoomAvailaibilityState extends State<RoomAvailaibility> {
  final auth = FirebaseAuth.instance;
  final firestorestream =
      FirebaseFirestore.instance.collection('hosteldata').snapshots();
  CollectionReference ref = FirebaseFirestore.instance.collection('hosteldata');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Room Availaibility"),
      body: Column(
        children: [
          heightspacer(20),
          StreamBuilder<QuerySnapshot>(
              stream: firestorestream,
              builder: (BuildContext context,
                  AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Text("some error");
                }
                return Expanded(
                  child: ListView.builder(
                      padding: EdgeInsets.all(10.h),
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, blockindex) {
                        int totalRooms = int.parse(
                            snapshot.data!.docs[blockindex]['totalrooms']);
                        return Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: Column(
                            children: [
                              Center(
                                child: Text(
                                  "Block " +
                                      snapshot.data!
                                          .docs[blockindex]['block_number']
                                          .toString(),
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20.sp),
                                ),
                              ),
                              ListView.builder(
                                  padding: EdgeInsets.all(10.h),
                                  itemCount: totalRooms,
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, roomindex) {
                                    return RoomCard(
                                        snapshot.data!.docs[blockindex],
                                        roomindex);
                                  }),
                            ],
                          ),
                        );
                      }),
                );
              }),
        ],
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  final QueryDocumentSnapshot document;
  final int roomindex;

  const RoomCard(this.document, this.roomindex);

  @override
  Widget build(BuildContext context) {
    // Fetch the capacity and current capacity values
    final capacity =
        int.parse(document['room_${roomindex + 1}_capacity'].toString());
    final currentCapacity =
        int.parse(document['room_${roomindex + 1}_currentcapacity'].toString());

    // Determine the status
    final status = (capacity == currentCapacity) ? 'Unavailable' : 'Available';
    final statusColor =
        (status == 'Available') ? Color(0xff2ecc71) : Color(0xffe74c3c);

    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30.r),
                topRight: Radius.circular(30.r),
                bottomLeft: Radius.circular(30.r)),
            border: Border.all(color: Colors.teal, width: 2)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                Image.asset(
                  "assets/images/bed.jpg",
                  height: 70.h,
                  width: 70.w,
                ),
                Text(
                  "Room :${roomindex + 1}",
                  style: TextStyle(fontSize: 16.sp),
                ),
                //Text(document['title'].toString()),
              ],
            ),
            widthspacer(15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Block :" + document['block_number'].toString(),
                  style: TextStyle(fontSize: 16.sp),
                ),
                heightspacer(5),
                Text(
                  "Capacity :" + capacity.toString(),
                  style: TextStyle(fontSize: 16.sp),
                ),
                heightspacer(5),
                Text(
                  "Current Capacity :" + currentCapacity.toString(),
                  style: TextStyle(fontSize: 16.sp),
                ),
                heightspacer(5),
                Row(
                  children: [
                    Text(
                      "Status :",
                      style: TextStyle(fontSize: 16.sp),
                    ),
                    widthspacer(10),
                    Container(
                      height: 30.h,
                      padding: const EdgeInsets.only(
                          left: 5, right: 5, bottom: 5, top: 2),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: statusColor),
                      child: Center(
                        child: Text(
                          textAlign: TextAlign.center,
                          status,
                          style:
                              TextStyle(fontSize: 16.sp, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



/*import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/changeroom.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class RoomAvailaibility extends StatefulWidget {
  const RoomAvailaibility({super.key});

  @override
  State<RoomAvailaibility> createState() => _RoomAvailaibilityState();
}

class _RoomAvailaibilityState extends State<RoomAvailaibility> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Room Availaibility"),
      body: Column(
        children: [
          heightspacer(20),
          ListView.builder(
              padding: EdgeInsets.all(10.h),
              itemCount: 2,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.all(10),
                  child: RoomCard(),
                );
              }),
        ],
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  const RoomCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30.r),
              topRight: Radius.circular(30.r),
              bottomLeft: Radius.circular(30.r)),
          border: Border.all(color: Color(0xff007b3b), width: 2)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              Image.asset(
                "assets/images/bed.jpg",
                height: 70.h,
                width: 70.w,
              ),
              const Text(
                "Room No: 202",
                style: TextStyle(fontWeight: FontWeight.bold),
              )
            ],
          ),
          widthspacer(15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Block",
                style: TextStyle(fontSize: 16.sp),
              ),
              heightspacer(5),
              Text(
                "Capacity",
                style: TextStyle(fontSize: 16.sp),
              ),
              heightspacer(5),
              Text(
                "Current Capacity",
                style: TextStyle(fontSize: 16.sp),
              ),
              heightspacer(5),
              Text(
                "Capacity",
                style: TextStyle(fontSize: 16.sp),
              ),
              heightspacer(5),
              Text(
                "Room Type",
                style: TextStyle(fontSize: 16.sp),
              ),
              heightspacer(5),
              Row(
                children: [
                  Text(
                    "Status",
                    style: TextStyle(fontSize: 16.sp),
                  ),
                  widthspacer(10),
                  Container(
                    height: 30.h,
                    padding: const EdgeInsets.only(
                        left: 5, right: 5, bottom: 5, top: 2),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Color(0xff2ecc71)),
                    child: Center(
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ChangeRoomscreen()));
                        },
                        child: Text(
                          textAlign: TextAlign.center,
                          "Available",
                          style:
                              TextStyle(fontSize: 16.sp, color: Colors.white),
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}*/
