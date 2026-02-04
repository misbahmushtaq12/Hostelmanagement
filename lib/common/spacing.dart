import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget heightspacer(double height) {
  return SizedBox(
    height: height.h,
  );
}

Widget widthspacer(double width) {
  return SizedBox(
    width: width.w,
  );
}
