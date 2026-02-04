import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/loadingcontroller.dart';
import 'package:hostelmanagementapp/common/roundbutton.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/forgotpassword.dart';
import 'package:hostelmanagementapp/homescreen.dart';
import 'package:hostelmanagementapp/register.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';
import 'package:provider/provider.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  final firestore = FirebaseFirestore.instance.collection('users');
  static final _studentformkey = GlobalKey<FormState>();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  final _auth = FirebaseAuth.instance;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => entercontroller(),
      child: Consumer<entercontroller>(builder: (context, provider, child) {
        return Scaffold(
            backgroundColor: Colors.white,
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
                child: Form(
                  key: _studentformkey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                          child: Image.asset(
                        "assets/images/iustlogo.jpg",
                        height: 250.h,
                      )),
                      heightspacer(30),
                      Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Login to your account',
                          style: TextStyle(
                              fontSize: 20.sp,
                              color: const Color(0xff333333),
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      heightspacer(25),
                      Text(
                        "Email",
                        style: TextStyle(fontSize: 15),
                      ),
                      heightspacer(15),
                      CustomTextField(
                        controller: email,
                        validator: (value) {
                          if (value == null ||
                              !value.contains('@gmail.com') ||
                              value.trim().isEmpty) {
                            return 'Please enter a valid Gmail address';
                          }
                          return null;
                        },
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xffd1d8ff))),
                        inputHint: 'Enter your email ',
                      ),
                      heightspacer(20),
                      Text(
                        "Password",
                        style: TextStyle(fontSize: 15),
                      ),
                      heightspacer(15),
                      CustomTextField(
                        controller: password,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter your password';
                          }
                          return null;
                        },
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xffd1d8ff))),
                        inputHint: 'Enter your password ',
                      ),
                      heightspacer(30),
                      RoundButton(
                          loading: provider.loading,
                          buttonText: 'Login',
                          onTap: () {
                            provider.enter();
                            signIn(email.text, password.text);
                          }),
                      heightspacer(10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account? "),
                          InkWell(
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            RegisterScreen()));
                              },
                              child: Text(
                                "Register",
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.teal,
                                    fontWeight: FontWeight.w200),
                              ))
                        ],
                      ),
                      heightspacer(10),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: InkWell(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => Forgotpassword()));
                            },
                            child: Text(
                              "Forgot Password",
                              style: TextStyle(color: Colors.red),
                            )),
                      ),
                    ],
                  ),
                ),
              ),
            ));
      }),
    );
  }

  void route() {
    User? user = FirebaseAuth.instance.currentUser;
    FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get()
        .then((DocumentSnapshot documentSnapshot) {
      if (documentSnapshot.exists) {
        if (documentSnapshot.get('role') == "student") {
          utilss().toastmessage("Login successful");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen()),
            (Route<dynamic> route) => false,
          );
        } else if (documentSnapshot.get('role') == "staff") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("You are a staff, login as admin")),
          );
        }
      } else {
        print('Document does not exist in the database');
        // Provide user feedback or navigate to an error page
      }
    });
  }

  void signIn(String email, String password) async {
    if (_studentformkey.currentState!.validate()) {
      try {
        UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        User? user = userCredential.user;

        // Check if email is verified
        if (user != null && user.emailVerified) {
          SessionController().userid = user.uid;
          //utilss().toastmessage("Login successful");
          route();
        } else if (user != null) {
          // Send verification email if not verified
          //await user.sendEmailVerification();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text("Please verify your email before logging in.")),
          );
        }
      } on FirebaseAuthException catch (e) {
        switch (e.code) {
          case "user-not-found":
            utilss().toastmessage("No user found for that email.");
            break;
          case "wrong-password":
            utilss().toastmessage("Wrong password provided.");
            break;
          case "invalid-email":
            utilss().toastmessage("Invalid email format.");
            break;
          default:
            utilss().toastmessage(e.message ?? "Login failed.");
        }
      }
    }
  }
}

/*import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/forgotpassword.dart';
import 'package:hostelmanagementapp/homescreen.dart';
import 'package:hostelmanagementapp/phone/phonenumber.dart';
import 'package:hostelmanagementapp/register.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  static final _studentformkey = GlobalKey<FormState>();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  final _auth = FirebaseAuth.instance;
  @override
  void dispose() {
    email.dispose();
    super.dispose();
    password.dispose();
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 20.h),
          child: Form(
            key: _studentformkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Image.asset(
                  "assets/images/iustlogo.jpg",
                  height: 250.h,
                )),
                heightspacer(30),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Login to your account',
                    style: TextStyle(
                        fontSize: 20.sp,
                        color: const Color(0xff333333),
                        fontWeight: FontWeight.w700),
                  ),
                ),
                heightspacer(25),
                Text(
                  "Email",
                  style: TextStyle(fontSize: 15),
                ),
                heightspacer(15),
                CustomTextField(
                  controller: email,
                  validator: (value) {
                    if (value == null ||
                        !value.contains('@') ||
                        value.trim().isEmpty) {
                      return 'please enter valid email';
                    } else {
                      return null;
                    }
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: 'Enter your email ',
                ),
                heightspacer(20),
                Text(
                  "Password",
                  style: TextStyle(fontSize: 15),
                ),
                heightspacer(15),
                CustomTextField(
                  controller: password,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'please enter valid password';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: 'Enter your password ',
                ),
                heightspacer(30),
                Custombutton(
                    buttonText: 'login',
                    buttoncolor: Colors.white,
                    onTap: () {
                      if (_studentformkey.currentState!.validate()) {
                        _auth
                            .signInWithEmailAndPassword(
                                email: email.text.toString(),
                                password: password.text.toString())
                            .then((value) {
                          SessionController().userid =
                              value.user!.uid.toString();
                          utilss().toastmessage(value.user!.email.toString());
                          Navigator.push(context,
                           MaterialPageRoute(
                                  builder: (context) => HomeScreen()));
                        }).onError((error, StackTrace) {
                          debugPrint(error.toString());
                          utilss().toastmessage(error.toString());
                        });
                      }
                    },
                    size: 16),
                heightspacer(10),
                InkWell(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => Loginwithphonenumber()));
                  },
                  child: Center(
                    child: Text(
                      "Login with Phone Number",
                      style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.black),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? "),
                    InkWell(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => RegisterScreen()));
                        },
                        child: Text(
                          "Register",
                          style: TextStyle(
                              fontSize: 14.sp, fontWeight: FontWeight.w200),
                        ))
                  ],
                ),
                heightspacer(10),
                Align(
                  alignment: Alignment.bottomRight,
                  child: InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => Forgotpassword()));
                      },
                      child: Text(
                        "Forgot Password",
                        style: TextStyle(color: Colors.red),
                      )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}*/
