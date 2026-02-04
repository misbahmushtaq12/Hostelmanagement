import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RoundButton extends StatelessWidget {
  final String buttonText;
  final Color? buttonColor;
  final VoidCallback onTap;
  final bool loading;
  final double? size;

  const RoundButton({
    super.key,
    required this.buttonText,
    this.buttonColor,
    required this.onTap,
    this.loading = false,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap, // Disable tap when loading
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color:
              buttonColor ?? Colors.teal, // Use buttonColor or default to green
          borderRadius: BorderRadius.circular(14.r),
        ),
        height: 50.h,
        child: Center(
          child: loading
              ? CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                )
              : Text(
                  buttonText,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
