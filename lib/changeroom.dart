import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class ChangeRoomscreen extends StatefulWidget {
  const ChangeRoomscreen({super.key});

  @override
  State<ChangeRoomscreen> createState() => _ChangeRoomscreenState();
}

class _ChangeRoomscreenState extends State<ChangeRoomscreen> {
  String? selectedBlock;
  String? selectedRoom;
  TextEditingController reason = TextEditingController();
  List<String> blockOptions = ['A', 'B'];
  List<String> roomOptionA = ['101', '102', '103'];
  List<String> roomOptionB = ['201', '202', '203'];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Change Room"),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Current Block No. and Room No.",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            heightspacer(10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Container(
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
                        " Room No. -201",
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
                              width: 1, color: Color(0xff2e8b57)),
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: Text(
                        " Block No.- B",
                        style: TextStyle(fontSize: 17.sp),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            heightspacer(10),
            Text(
              "Shift to  Block No. and Room No.",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            heightspacer(10),
            Row(
              children: [
                Container(
                  height: 50.h,
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                        side: const BorderSide(
                            width: 1, color: Color(0xff2e8b57)),
                        borderRadius: BorderRadius.circular(14.r)),
                  ),
                  child: Row(
                    children: [
                      widthspacer(20),
                      const Text("Block No."),
                      widthspacer(8),
                      DropdownButton(
                        value: selectedBlock,
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedBlock = newValue;
                            selectedRoom = null;
                          });
                        },
                        items: blockOptions.map((String block) {
                          return DropdownMenuItem(
                              value: block, child: Text(block));
                        }).toList(),
                      ),
                      widthspacer(20),
                    ],
                  ),
                ),
                widthspacer(15),
                Container(
                  height: 50.h,
                  decoration: ShapeDecoration(
                    shape: RoundedRectangleBorder(
                        side: const BorderSide(
                            width: 1, color: Color(0xff2e8b57)),
                        borderRadius: BorderRadius.circular(14.r)),
                  ),
                  child: Row(
                    children: [
                      widthspacer(20),
                      const Text("Room No."),
                      widthspacer(8),
                      DropdownButton<String>(
                        value: selectedRoom,
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedRoom = newValue;
                          });
                        },
                        items:
                            (selectedBlock == "A" ? roomOptionA : roomOptionB)
                                .map((String room) {
                          return DropdownMenuItem<String>(
                            value: room,
                            child: Text(room),
                          );
                        }).toList(),
                      ),
                      widthspacer(20),
                    ],
                  ),
                )
              ],
            ),
            heightspacer(20),
            Text(
              "Reason For Change",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            heightspacer(10),
            CustomTextField(
              controller: reason,
              inputHint: "Write your Reason",
            ),
            heightspacer(30),
            Custombutton(buttonText: "Submit", onTap: () {})
          ],
        ),
      ),
    );
  }
}
