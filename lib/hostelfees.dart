import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

class HostelFFeesScreen extends StatefulWidget {
  const HostelFFeesScreen({super.key});

  @override
  State<HostelFFeesScreen> createState() => _HostelFFeesScreenState();
}

class _HostelFFeesScreenState extends State<HostelFFeesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Hostel Fee"),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(child: Image.asset("assets/images/iusthostel.jpg")),
            heightspacer(20),
            Container(
              width: double.maxFinite,
              decoration: ShapeDecoration(
                shape: RoundedRectangleBorder(
                  side: BorderSide(width: 4, color: Color(0xff2e8857)),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heightspacer(20),
                    Text(
                      "Hostel Details",
                      style: TextStyle(
                          fontSize: 20.sp, fontWeight: FontWeight.w700),
                    ),
                    heightspacer(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              "Block No.",
                              style: TextStyle(
                                fontSize: 16.sp,
                              ),
                            ),
                            Text(
                              "B",
                              style: TextStyle(
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              "Room No.",
                              style: TextStyle(
                                fontSize: 16.sp,
                              ),
                            ),
                            Text(
                              "201",
                              style: TextStyle(
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                    heightspacer(20),
                    Text(
                      "Payment Details",
                      style: TextStyle(
                          fontSize: 20.sp, fontWeight: FontWeight.w700),
                    ),
                    heightspacer(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Maintainance Charges : ",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                        Text(
                          " Rs 3000",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                    heightspacer(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Parking Charges : ",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                        Text(
                          " Rs 3000",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                    heightspacer(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Room Water Charges : ",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                        Text(
                          " Rs 3000",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                    heightspacer(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Room Charges : ",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                        Text(
                          " Rs 5000",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                    heightspacer(20),
                    const Divider(color: Colors.black),
                    heightspacer(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total Amount : ",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                        Text(
                          " Rs 8000",
                          style: TextStyle(
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                    heightspacer(20)
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
