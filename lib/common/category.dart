import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/spacing.dart';

// ignore: must_be_immutable
class CategoryCard extends StatelessWidget {
  String category;
  String image;
  VoidCallback ontap;
  CategoryCard(
      {Key? key,
      required this.category,
      required this.image,
      required this.ontap})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: ontap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Container(
          decoration: const ShapeDecoration(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  //topRight: Radius.circular(30),
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              shadows: [
                BoxShadow(
                  color: Color.fromARGB(125, 139, 46, 46),
                  blurRadius: 4,
                  offset: Offset(1, 4),
                  spreadRadius: 0,
                )
              ]),
          child: Column(
            children: [
              SizedBox(
                height: 80.h,
                width: 80.w,
                child: Image.asset(
                  image,
                  fit: BoxFit.fitWidth,
                ),
              ),
              heightspacer(10),
              Text(
                category,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Color.fromARGB(255, 51, 51, 51), fontSize: 15.sp),
              ),
              heightspacer(10)
            ],
          ),
        ),
      ),
    );
  }
}
