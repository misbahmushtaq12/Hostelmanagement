import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Custombutton extends StatelessWidget {
  final String buttonText;
  final Color? buttoncolor;
  final VoidCallback onTap;
  final double? size;
  const Custombutton(
      {super.key,
      required this.buttonText,
      this.buttoncolor,
      required this.onTap,
      this.size});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.maxFinite,
        decoration: BoxDecoration(
            color: Colors.teal, borderRadius: BorderRadius.circular(14.r)),
        height: 50.h,
        child: Center(
          child: Text(
            buttonText,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
