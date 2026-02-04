import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/admin/admindashboard.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/loadingcontroller.dart';
import 'package:hostelmanagementapp/common/roundbutton.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:provider/provider.dart';

class CreateStaffScreen extends StatefulWidget {
  const CreateStaffScreen({super.key});

  @override
  State<CreateStaffScreen> createState() => _CreateStaffScreenState();
}

class _CreateStaffScreenState extends State<CreateStaffScreen> {
  User? createdStaffUser;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance.collection('users');
  final firestaff = FirebaseFirestore.instance.collection('staff');
  static final _staffformkey = GlobalKey<FormState>();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController phonenumber = TextEditingController();
  TextEditingController jobRole = TextEditingController();
  TextEditingController smsCodeController = TextEditingController();

  bool isPhoneNumberFieldEnabled = true;

  bool isPhoneVerified = false;
  String? verificationId;
  User? tempUser;

  bool registrationComplete = false;

  @override
  void dispose() {
    email.dispose();
    firstname.dispose();
    lastname.dispose();
    username.dispose();
    phonenumber.dispose();
    password.dispose();
    jobRole.dispose();
    super.dispose();
    smsCodeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          if (!registrationComplete) {
            bool shouldPop = await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Cancel creation'),
                content: Text('Are you sure you want to cancel the creation?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text('No'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text('Yes'),
                  ),
                ],
              ),
            );
            if (shouldPop) {
              if (createdStaffUser != null) {
                await createdStaffUser!.delete();
              }
              return true;
            }
            return false;
          }
          return true;
        },
        child: Scaffold(
            appBar: buildAppbar(context, "Create Staff"),
            body: ChangeNotifierProvider(
                create: (_) => entercontroller(),
                child: Consumer<entercontroller>(
                    builder: (context, provider, child) {
                  return SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 15.w, vertical: 10.h),
                      child: Form(
                        key: _staffformkey,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Username"),
                              CustomTextField(
                                controller: username,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Username is required';
                                  }
                                  return null;
                                },
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xffd1d8ff)),
                                ),
                                inputHint: 'Enter Staff Username',
                              ),
                              heightspacer(15),
                              Text(
                                "First Name",
                                style: TextStyle(fontSize: 15),
                              ),
                              CustomTextField(
                                controller: firstname,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'First Name is required';
                                  }
                                  return null;
                                },
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xffd1d8ff)),
                                ),
                                inputHint: "Enter Staff's First Name",
                              ),
                              heightspacer(15),
                              Text(
                                "Last Name",
                                style: TextStyle(fontSize: 15),
                              ),
                              CustomTextField(
                                controller: lastname,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Last Name is Required';
                                  }
                                  return null;
                                },
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xffd1d8ff)),
                                ),
                                inputHint: "Enter Staff's Last Name",
                              ),
                              heightspacer(15),
                              const Text(
                                "Email",
                                style: TextStyle(fontSize: 15),
                              ),
                              CustomTextField(
                                controller: email,
                                validator: emailValidator,
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xffd1d8ff)),
                                ),
                                inputHint: "Enter Staff's Email",
                              ),
                              heightspacer(15),
                              const Text(
                                "Job Role",
                                style: TextStyle(fontSize: 15),
                              ),
                              CustomTextField(
                                controller: jobRole,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Job Role is Required';
                                  }
                                  return null;
                                },
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xffd1d8ff)),
                                ),
                                inputHint: "Enter Staff's Job Role",
                              ),
                              heightspacer(15),
                              const Text(
                                "Password",
                                style: TextStyle(fontSize: 15),
                              ),
                              CustomTextField(
                                controller: password,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Password is required';
                                  }
                                  return null;
                                },
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xffd1d8ff)),
                                ),
                                inputHint: 'Enter Password',
                              ),
                              heightspacer(15),
                              const Text(
                                "Phone Number",
                                style: TextStyle(fontSize: 15),
                              ),
                              CustomTextField(
                                enabled: isPhoneNumberFieldEnabled,
                                controller: phonenumber,
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Phone Number is required';
                                  }
                                  return null;
                                },
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xffd1d8ff)),
                                ),
                                inputHint: "Enter Staff's Phone Number",
                              ),
                              heightspacer(15),
                              if (verificationId != null &&
                                  !isPhoneVerified) ...[
                                Text("Verification Code",
                                    style: TextStyle(fontSize: 15.sp)),
                                CustomTextField(
                                  controller: smsCodeController,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter the verification code';
                                    }
                                    return null;
                                  },
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                        color: Color(0xffd1d8ff)),
                                  ),
                                  inputHint: 'Enter the Verification Code',
                                ),
                                heightspacer(15),
                                SizedBox(
                                  width: 100.w,
                                  child: RoundButton(
                                    loading: provider.loadingVerification,
                                    onTap: () {
                                      provider.enterVerification();
                                      if (smsCodeController.text.isNotEmpty) {
                                        verifyPhoneNumber();
                                      }
                                    },
                                    buttonText: "Verify",
                                  ),
                                ),
                              ],
                              heightspacer(40),
                              RoundButton(
                                loading: provider.loading,
                                buttonText: "Create Staff",
                                onTap: () {
                                  provider.enter();
                                  if (_staffformkey.currentState!.validate()) {
                                    if (!isPhoneVerified) {
                                      sendVerificationCode();
                                    } else
                                      createStaff();
                                  }
                                },
                              ),
                            ]),
                      ),
                    ),
                  );
                }))));
  }

  Future<void> sendVerificationCode() async {
    try {
      final phoneNumber = phonenumber.text.trim();
      //final confirmation =
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) {
          // This callback is called when the phone number is automatically verified
        },
        verificationFailed: (FirebaseAuthException e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Verification failed: ${e.message}")),
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          this.verificationId = verificationId;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Verification code sent to $phoneNumber")),
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          this.verificationId = verificationId;
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    } finally {}
  }

  Future<void> verifyPhoneNumber() async {
    setState(() {
      isPhoneNumberFieldEnabled = false;
    });

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: smsCodeController.text.trim(),
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      if (userCredential.user != null) {
        setState(() {
          isPhoneVerified = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Phone number verified successfully")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Verification failed. Please try again.")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    } finally {}
  }

  Future<void> createStaff() async {
    try {
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );
      createdStaffUser = userCredential.user;
      User? user = userCredential.user;

      if (user != null) {
        await user.sendEmailVerification();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registration successful. Please verify staff\'s email before logging in.',
            ),
          ),
        );
        registrationComplete = false;

        await _showEmailVerificationDialog(user);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error: ${e.toString()}',
          ),
        ),
      );
    }
  }

  Future<void> _showEmailVerificationDialog(User user) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Verify Email'),
          content: const Text(
              'A verification email has been sent to the staff\'s email address. Please check their inbox and verify their email.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Staff has Verified'),
              onPressed: () async {
                await user.reload();
                User updatedUser = _auth.currentUser!;

                if (updatedUser.emailVerified) {
                  await _saveStaffDataToFirestore(updatedUser.uid);
                  Navigator.pop(context);
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (context) => Adminhome()));
                } else {
                  await Future.delayed(Duration(seconds: 5));
                  // Delete the user from Firebase Authentication
                  await updatedUser.delete();

                  setState(() {
                    registrationComplete = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Email is not verified. The creation has been canceled.',
                      ),
                    ),
                  );

                  Navigator.of(context).pop();
                }
              },
            ),
            TextButton(
              child: Text('Cancel'),
              onPressed: () async {
                // Delete the user from Firebase Authentication
                await createdStaffUser?.delete();

                setState(() {
                  registrationComplete = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Creation canceled.',
                    ),
                  ),
                );

                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveStaffDataToFirestore(String staffId) async {
    try {
      Map<String, dynamic> staffData = {
        'phonenumber': phonenumber.text.trim(),
        'id': staffId,
        'emailid': email.text.trim(),
        'jobrole': jobRole.text.trim(),
        'role': 'staff',
        'profile': '',
        'username': username.text.trim(),
        'firstname': firstname.text.trim(),
        'lastname': lastname.text.trim(),
      };

      await firestaff.doc(staffId).set(staffData);
      await firestore.doc(staffId).set(staffData);

      setState(() {
        registrationComplete = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving staff data: ${e.toString()}'),
        ),
      );
    }
  }
}

String? emailValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter a valid email';
  } else if (!value.endsWith('@gmail.com')) {
    return 'Please enter a valid Gmail address';
  } else {
    return null;
  }
}
/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class CreateStaffScreen extends StatefulWidget {
  const CreateStaffScreen({super.key});

  @override
  State<CreateStaffScreen> createState() => _CreateStaffScreenState();
}

class _CreateStaffScreenState extends State<CreateStaffScreen> {
  bool loading = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance.collection('users');
  final firestaff = FirebaseFirestore.instance.collection('staff');
  static final _staffformkey = GlobalKey<FormState>();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController phonenumber = TextEditingController();
  TextEditingController jobRole = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    firstname.dispose();
    lastname.dispose();
    username.dispose();
    phonenumber.dispose();
    password.dispose();
    jobRole.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Create Staff"),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          child: Form(
            key: _staffformkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Username"),
                CustomTextField(
                  controller: username,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Username is required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: 'Enter Staff Username',
                ),
                heightspacer(15),
                Text(
                  "First Name",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: firstname,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'First Name is required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: "Enter Staff's First Name",
                ),
                heightspacer(15),
                Text(
                  "Last Name",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: lastname,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Last Name is Required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: "Enter Staff's Last Name",
                ),
                heightspacer(15),
                const Text(
                  "Email",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: email,
                  validator: emailValidator,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: "Enter Staff's Email",
                ),
                heightspacer(15),
                const Text(
                  "Job Role",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: jobRole,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Job Role is Required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: "Enter Staff's Job Role",
                ),
                heightspacer(15),
                const Text(
                  "Password",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: password,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Password is required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: 'Enter Password',
                ),
                heightspacer(15),
                const Text(
                  "Phone Number",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: phonenumber,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Phone Number is required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: "Enter Staff's Phone Number",
                ),
                heightspacer(40),
                Custombutton(
                  buttonText: "Create Staff",
                  onTap: () {
                    if (_staffformkey.currentState!.validate()) {
                      createStaff();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> createStaff() async {
    setState(() {
      loading = true;
    });

    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );
      
      String newStaffId = userCredential.user!.uid;

      await firestaff.doc(newStaffId).set({
        'phonenumber': phonenumber.text.trim(),
        'id': newStaffId,
        'emailid': email.text.trim(),
        'jobrole': jobRole.text.trim(),
        'role': 'staff',
        'profile': '',
        'username': username.text.trim(),
        'firstname': firstname.text.trim(),
        'lastname': lastname.text.trim(),
      });

      await firestore.doc(newStaffId).set({
        'phonenumber': phonenumber.text.trim(),
        'id': newStaffId,
        'profile': '',
        'emailid': email.text.trim(),
        'jobrole': jobRole.text.trim(),
        'role': 'staff',
        'username': username.text.trim(),
        'firstname': firstname.text.trim(),
        'lastname': lastname.text.trim(),
      });

      await userCredential.user!.sendEmailVerification();

      utilss().toastmessage("An email has been sent to the staff's email.");
    } catch (e) {
      utilss().toastmessage(e.toString());
    } finally {
      setState(() {
        loading = false;
      });
    }
    Navigator.pop(context);
  }
}

String? emailValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Please enter a valid email';
  } else if (!value.endsWith('@gmail.com')) {
    return 'Please enter a valid Gmail address';
  } else {
    return null;
  }
}*/


/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class CreateStaffScreen extends StatefulWidget {
  const CreateStaffScreen({super.key});

  @override
  State<CreateStaffScreen> createState() => _CreateStaffScreenState();
}

class _CreateStaffScreenState extends State<CreateStaffScreen> {
  bool loading = false;
  FirebaseAuth _auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance.collection('users');
  static final _Staffformkey = GlobalKey<FormState>();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController phonenumber = TextEditingController();
  TextEditingController Jobrole = TextEditingController();
  @override
  void dispose() {
    email.dispose();
    firstname.dispose();
    lastname.dispose();
    username.dispose();
    phonenumber.dispose();
    super.dispose();
    password.dispose();
    Jobrole.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Create Staff"),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          child: Form(
            key: _Staffformkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Username",
                ),
                CustomTextField(
                  controller: username,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Username is required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: 'Enter Staff Username ',
                ),
                heightspacer(15),
                Text(
                  "First Name",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: firstname,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'First Name is required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: "Enter Staff's First Name ",
                ),
                heightspacer(15),
                Text(
                  "Last Name",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: lastname,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Last Name is Required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: "Enter Staff's Last Name ",
                ),
                heightspacer(15),
                Text(
                  "Email",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: email,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Email is Required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: "Enter Staff's emailid ",
                ),
                heightspacer(15),
                Text(
                  "Job Role",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: Jobrole,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Job is Required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: "Enter staff's Job ",
                ),
                heightspacer(15),
                Text(
                  "Password",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: password,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Password is required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: 'Enter  Password ',
                ),
                heightspacer(15),
                Text(
                  "Phone Number",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: phonenumber,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Phone Number is required';
                    }
                    return null;
                  },
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                  inputHint: "Enter Staff's Phone Number ",
                ),
                heightspacer(40),
                Custombutton(
                    buttonText: "Create Staff",
                    onTap: () {
                      if (_Staffformkey.currentState!.validate()) {
                        if (_Staffformkey.currentState!.validate()) {
                          setState(() {
                            loading = true;
                          });
                          _auth
                              .createUserWithEmailAndPassword(
                                  email: email.text.toString().trim(),
                                  password: password.text.toString().trim())
                              .then((value) {
                            SessionController().userid =
                                value.user!.uid.toString();
                            setState(() {
                              loading = false;
                            });
                          }).onError((error, stackTrace) {
                            utilss().toastmessage(error.toString());
                            setState(() {
                              loading = false;
                            });
                          });
                          setState(() {
                            loading = true;
                          });

                          firestore.doc(SessionController().userid).set({
                            'phonenumber': phonenumber.text.toString(),
                            "id": SessionController().userid,
                            "emailid": email.text.toString(),
                            'jobrole': Jobrole.text.toString(),
                            'role': 'staff',
                            "username": username.text.toString(),
                            "firstname": firstname.text.toString(),
                            "lastname": lastname.text.toString()
                          }).then((value) {
                            utilss().toastmessage("staff created ");
                          }).onError((error, stacktrace) {
                            utilss().toastmessage(error.toString());
                          });
                        }
                      }
                    })
              ],
            ),
          ),
        ),
      ),
    );
  }
}
*/