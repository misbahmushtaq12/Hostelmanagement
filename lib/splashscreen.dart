import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/spashservices.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => SplashscreenState();
}

class SplashscreenState extends State<Splashscreen> {
  SplashServices splashscreen = SplashServices();
  void initState() {
    // TODO: implement initState
    super.initState();
    splashscreen.islogin(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: Image.asset("assets/images/iustlogo.jpg"),
          ),
          heightspacer(10),
          Column(
            children: [
              Text(
                "CampusSphere",
                style: TextStyle(fontSize: 25.sp, fontWeight: FontWeight.bold),
              ),
              //Text(
              //  "Revolutionizing Hostel Life",
              // style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w300),
              // )
            ],
          )
        ],
      ),
    );
  }
}
