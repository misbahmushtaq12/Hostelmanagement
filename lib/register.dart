import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/loadingcontroller.dart';
import 'package:hostelmanagementapp/common/roundbutton.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/loginscreen.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static final _registerformkey = GlobalKey<FormState>();

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController phonenumber = TextEditingController();
  TextEditingController smsCodeController = TextEditingController();

  final firestore = FirebaseFirestore.instance.collection('users');
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? selectedBlock;
  String? selectedRoom;
  List<String> roomOptions = [];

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
    smsCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (!registrationComplete) {
          bool shouldPop = await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Cancel Registration'),
              content:
                  Text('Are you sure you want to cancel the registration?'),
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
            User? currentUser = _auth.currentUser;
            if (currentUser != null) {
              await currentUser.delete();
            }
            return true;
          }
          return false;
        }
        return true;
      },
      child: Scaffold(
          backgroundColor: Colors.white,
          body: ChangeNotifierProvider(
            create: (_) => entercontroller(),
            child: Consumer<entercontroller>(
              builder: (context, provider, child) {
                return SingleChildScrollView(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
                    child: Form(
                      key: _registerformkey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          heightspacer(40),
                          Center(
                            child: Image.asset(
                              "assets/images/iustlogo.jpg",
                              height: 150.h,
                              width: 150.w,
                            ),
                          ),
                          heightspacer(30),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              "Register your account",
                              style: TextStyle(
                                fontSize: 20.sp,
                                color: const Color(0xff333333),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          heightspacer(25),
                          Text("Username", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: username,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a valid username';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Username ',
                          ),
                          heightspacer(15),
                          Text("First Name", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: firstname,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a valid first name';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your First Name ',
                          ),
                          heightspacer(15),
                          Text("Last Name", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: lastname,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a valid last name';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Last Name ',
                          ),
                          heightspacer(15),
                          const Text("Email", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: email,
                            validator: emailValidator,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Email ',
                          ),
                          heightspacer(15),
                          Text("Password", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: password,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a valid password';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Password ',
                          ),
                          heightspacer(15),
                          Text("Phone Number", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            enabled: isPhoneNumberFieldEnabled,
                            controller: phonenumber,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a valid phone number';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Phone Number ',
                          ),
                          heightspacer(15),
                          if (verificationId != null && !isPhoneVerified) ...[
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
                                borderSide:
                                    const BorderSide(color: Color(0xffd1d8ff)),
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
                          heightspacer(15),
                          Row(
                            children: [
                              Container(
                                height: 50.h,
                                decoration: ShapeDecoration(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                        width: 1,
                                        color:
                                            Color.fromARGB(255, 100, 141, 137)),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    widthspacer(20),
                                    const Text("Block No."),
                                    widthspacer(8),
                                    StreamBuilder<QuerySnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('hosteldata')
                                          .snapshots(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasError) {
                                          return Text(
                                              'Error: ${snapshot.error}');
                                        }

                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return CircularProgressIndicator();
                                        }

                                        List<String> blockOptions =
                                            snapshot.data!.docs.map((doc) {
                                          String docId = doc.id;
                                          if (docId.startsWith('block_')) {
                                            return docId.substring(
                                                6); // Remove 'block_'
                                          }
                                          return docId;
                                        }).toList();

                                        return DropdownButton<String>(
                                          value: selectedBlock,
                                          onChanged: (String? newValue) {
                                            setState(() {
                                              selectedBlock = newValue;
                                              selectedRoom = null;
                                              fetchRoomsForBlock(newValue!);
                                            });
                                          },
                                          items:
                                              blockOptions.map((String block) {
                                            return DropdownMenuItem<String>(
                                              value: block,
                                              child: Text(block),
                                            );
                                          }).toList(),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              widthspacer(10),
                              Container(
                                height: 50.h,
                                decoration: ShapeDecoration(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                        width: 1,
                                        color:
                                            Color.fromARGB(255, 78, 111, 108)),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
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
                                      items: roomOptions.map((String room) {
                                        return DropdownMenuItem<String>(
                                          value: room,
                                          child: Text(room),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          heightspacer(30),
                          SizedBox(
                            width: double.infinity,
                            child: RoundButton(
                              loading: provider.loading,
                              onTap: () {
                                provider.enter();
                                if (_registerformkey.currentState!.validate()) {
                                  if (!isPhoneVerified) {
                                    sendVerificationCode();
                                  } else if (_registerformkey.currentState!
                                      .validate()) {
                                    if (selectedBlock == null ||
                                        selectedRoom == null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'Please select a block and a room.'),
                                        ),
                                      );
                                    } else {
                                      register();
                                    }
                                  }
                                }
                              },
                              buttonText: 'Register',
                            ),
                          ),
                          heightspacer(15),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              "Already have an account?",
                              style: TextStyle(
                                fontSize: 15.sp,
                                color: const Color(0xff333333),
                              ),
                            ),
                          ),
                          heightspacer(10),
                          Align(
                            alignment: Alignment.center,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => Loginscreen(),
                                  ),
                                );
                              },
                              child: Text(
                                "Login",
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.teal,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          )),
    );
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

  Future<void> register() async {
    try {
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.text.toString().trim(),
        password: password.text.toString().trim(),
      );

      User? user = userCredential.user;
      SessionController().userid = user?.uid.toString();

      if (user != null) {
        await user.sendEmailVerification();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registration successful. Please verify your email before logging in.',
            ),
          ),
        );

        // Set registrationComplete to false initially
        registrationComplete = false;

        // Show a screen or dialog instructing the user to verify their email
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
          title: Text('Verify Email'),
          content: const Text(
              'A verification email has been sent to your email address. Please check your inbox and verify your email.'),
          actions: <Widget>[
            TextButton(
              child: Text('I Have Verified'),
              onPressed: () async {
                // Reload user to check if email is verified
                await user.reload();
                User updatedUser = _auth.currentUser!;

                if (updatedUser.emailVerified) {
                  // Save user data to Firestore
                  await firestore.doc(updatedUser.uid).set({
                    'username': username.text,
                    'firstname': firstname.text,
                    'lastname': lastname.text,
                    'emailid': email.text,
                    'profile': '',
                    'role': 'student',
                    'id': updatedUser.uid,
                    'phonenumber': phonenumber.text.toString(),
                    'blocknumber': selectedBlock,
                    'roomnumber': selectedRoom,
                  });
                  if (selectedBlock != null && selectedRoom != null) {
                    await incrementRoomCount(selectedBlock!, selectedRoom!);
                  }

                  Navigator.of(context).pop();
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (context) => Loginscreen()));

                  setState(() {
                    registrationComplete = true;
                  });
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
                        'Email is not verified. The registration has been canceled.',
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
                await user.delete();

                setState(() {
                  registrationComplete = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Registration canceled.',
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

  Future<void> incrementRoomCount(String block, String room) async {
    try {
      final blockRef = FirebaseFirestore.instance
          .collection('hosteldata')
          .doc('block_$block');

      // Fetch current data
      final blockDoc = await blockRef.get();
      if (blockDoc.exists) {
        // var roomData = blockDoc.data()?['room_${room}_currentcapacity'];

        // Convert roomData to an integer if it's a string
        /* int roomCapacity;
        if (roomData is int) {
          roomCapacity = roomData;
        } else if (roomData is String) {
          roomCapacity = int.parse(roomData);
        } else {
          throw Exception("Invalid data type for room capacity");
        }*/

        // Increment room capacity
        await blockRef
            .update({'room_${room}_currentcapacity': FieldValue.increment(1)});
      } else {
        throw Exception("Block document does not exist");
      }
    } catch (e) {
      // Handle errors and provide more detailed feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating room count: $e")),
      );
    }
  }

  Future<void> fetchRoomsForBlock(String block) async {
    try {
      var blockData = await FirebaseFirestore.instance
          .collection('hosteldata')
          .doc('block_$block')
          .get();

      if (blockData.exists) {
        var totalRoomsField = blockData.data()?['totalrooms'];
        List<String> availableRooms = [];

        int totalRooms = 0;

        if (totalRoomsField is int) {
          totalRooms = totalRoomsField;
        } else if (totalRoomsField is String) {
          totalRooms = int.tryParse(totalRoomsField) ?? 0;
        }

        // Generate room options and filter them based on capacity
        for (int i = 1; i <= totalRooms; i++) {
          // Fetch room capacity and current capacity
          var roomCapacityData = blockData.data()?['room_${i}_capacity'];
          var roomCurrentCapacityData =
              blockData.data()?['room_${i}_currentcapacity'];

          // Convert to int if necessary
          int? roomCapacity = roomCapacityData is int
              ? roomCapacityData
              : int.tryParse(roomCapacityData?.toString() ?? '');
          int? roomCurrentCapacity = roomCurrentCapacityData is int
              ? roomCurrentCapacityData
              : int.tryParse(roomCurrentCapacityData?.toString() ?? '');

          // Check if capacities are valid and if there's available space
          if (roomCapacity != null &&
              roomCurrentCapacity != null &&
              roomCurrentCapacity < roomCapacity) {
            availableRooms.add(i.toString());
          }
        }

        // Update the UI with the filtered room options
        setState(() {
          roomOptions = availableRooms;
          selectedRoom = null;
        });
      }
    } catch (e) {
      // Handle errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching rooms : $e")),
      );
    }
  }

  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }
}
/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/loadingcontroller.dart';
import 'package:hostelmanagementapp/common/roundbutton.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/loginscreen.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static final _registerformkey = GlobalKey<FormState>();

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController phonenumber = TextEditingController();
  TextEditingController smsCodeController = TextEditingController();

  final firestore = FirebaseFirestore.instance.collection('users');
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? selectedBlock;
  String? selectedRoom;
  List<String> roomOptions = [];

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
    smsCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (!registrationComplete) {
          bool shouldPop = await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Cancel Registration'),
              content:
                  Text('Are you sure you want to cancel the registration?'),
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
            User? currentUser = _auth.currentUser;
            if (currentUser != null) {
              await currentUser.delete();
            }
            return true;
          }
          return false;
        }
        return true;
      },
      child: Scaffold(
          backgroundColor: Colors.white,
          body: ChangeNotifierProvider(
            create: (_) => entercontroller(),
            child: Consumer<entercontroller>(
              builder: (context, provider, child) {
                return SingleChildScrollView(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
                    child: Form(
                      key: _registerformkey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          heightspacer(40),
                          Center(
                            child: Image.asset(
                              "assets/images/iustlogo.jpg",
                              height: 150.h,
                              width: 150.w,
                            ),
                          ),
                          heightspacer(30),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              "Register your account",
                              style: TextStyle(
                                fontSize: 20.sp,
                                color: const Color(0xff333333),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          heightspacer(25),
                          Text("Username", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: username,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a valid username';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Username ',
                          ),
                          heightspacer(15),
                          Text("First Name", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: firstname,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a valid first name';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your First Name ',
                          ),
                          heightspacer(15),
                          Text("Last Name", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: lastname,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a valid last name';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Last Name ',
                          ),
                          heightspacer(15),
                          const Text("Email", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: email,
                            validator: emailValidator,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Email ',
                          ),
                          heightspacer(15),
                          Text("Password", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            controller: password,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a valid password';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Password ',
                          ),
                          heightspacer(15),
                          Text("Phone Number", style: TextStyle(fontSize: 15)),
                          CustomTextField(
                            enabled: isPhoneNumberFieldEnabled,
                            controller: phonenumber,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a valid phone number';
                              }
                              return null;
                            },
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide:
                                  const BorderSide(color: Color(0xffd1d8ff)),
                            ),
                            inputHint: 'Enter your Phone Number ',
                          ),
                          heightspacer(15),
                          if (verificationId != null && !isPhoneVerified) ...[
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
                                borderSide:
                                    const BorderSide(color: Color(0xffd1d8ff)),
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
                          heightspacer(15),
                          Row(
                            children: [
                              Container(
                                height: 50.h,
                                decoration: ShapeDecoration(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                        width: 1, color: Color(0xff2e8b57)),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    widthspacer(20),
                                    const Text("Block No."),
                                    widthspacer(8),
                                    StreamBuilder<QuerySnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('hosteldata')
                                          .snapshots(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasError) {
                                          return Text(
                                              'Error: ${snapshot.error}');
                                        }

                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return CircularProgressIndicator();
                                        }

                                        List<String> blockOptions =
                                            snapshot.data!.docs.map((doc) {
                                          String docId = doc.id;
                                          if (docId.startsWith('block_')) {
                                            return docId.substring(
                                                6); // Remove 'block_'
                                          }
                                          return docId;
                                        }).toList();

                                        return DropdownButton<String>(
                                          value: selectedBlock,
                                          onChanged: (String? newValue) {
                                            setState(() {
                                              selectedBlock = newValue;
                                              selectedRoom = null;
                                              fetchRoomsForBlock(newValue!);
                                            });
                                          },
                                          items:
                                              blockOptions.map((String block) {
                                            return DropdownMenuItem<String>(
                                              value: block,
                                              child: Text(block),
                                            );
                                          }).toList(),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              widthspacer(10),
                              Container(
                                height: 50.h,
                                decoration: ShapeDecoration(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                        width: 1, color: Color(0xff2e8b57)),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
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
                                      items: roomOptions.map((String room) {
                                        return DropdownMenuItem<String>(
                                          value: room,
                                          child: Text(room),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          heightspacer(30),
                          SizedBox(
                            width: double.infinity,
                            child: RoundButton(
                              loading: provider.loading,
                              onTap: () {
                                provider.enter();
                                if (_registerformkey.currentState!.validate()) {
                                  if (!isPhoneVerified) {
                                    sendVerificationCode();
                                  } else if (_registerformkey.currentState!
                                      .validate()) {
                                    if (selectedBlock == null ||
                                        selectedRoom == null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'Please select a block and a room.'),
                                        ),
                                      );
                                    } else {
                                      register();
                                    }
                                  }
                                }
                              },
                              buttonText: 'Register',
                            ),
                          ),
                          heightspacer(15),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              "Already have an account?",
                              style: TextStyle(
                                fontSize: 15.sp,
                                color: const Color(0xff333333),
                              ),
                            ),
                          ),
                          heightspacer(10),
                          Align(
                            alignment: Alignment.center,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => Loginscreen(),
                                  ),
                                );
                              },
                              child: Text(
                                "Login",
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          )),
    );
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

  Future<void> register() async {
    try {
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.text.toString().trim(),
        password: password.text.toString().trim(),
      );

      User? user = userCredential.user;
      SessionController().userid = user?.uid.toString();

      if (user != null) {
        await user.sendEmailVerification();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Registration successful. Please verify your email before logging in.',
            ),
          ),
        );

        // Set registrationComplete to false initially
        registrationComplete = false;

        // Show a screen or dialog instructing the user to verify their email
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
          title: Text('Verify Email'),
          content: const Text(
              'A verification email has been sent to your email address. Please check your inbox and verify your email.'),
          actions: <Widget>[
            TextButton(
              child: Text('I Have Verified'),
              onPressed: () async {
                // Reload user to check if email is verified
                await user.reload();
                User updatedUser = _auth.currentUser!;

                if (updatedUser.emailVerified) {
                  // Save user data to Firestore
                  await firestore.doc(updatedUser.uid).set({
                    'username': username.text,
                    'firstname': firstname.text,
                    'lastname': lastname.text,
                    'emailid': email.text,
                    'profile': '',
                    'role': 'student',
                    'id': updatedUser.uid,
                    'phonenumber': phonenumber.text.toString(),
                    'blocknumber': selectedBlock,
                    'roomnumber': selectedRoom,
                  });

                  Navigator.of(context).pop();
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (context) => Loginscreen()));

                  setState(() {
                    registrationComplete = true;
                  });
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
                        'Email is not verified. The registration has been canceled.',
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
                await user.delete();

                setState(() {
                  registrationComplete = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Registration canceled.',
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

  Future<void> fetchRoomsForBlock(String block) async {
    try {
      var blockData = await FirebaseFirestore.instance
          .collection('hosteldata')
          .doc('block_$block')
          .get();

      if (blockData.exists) {
        var totalRoomsField = blockData.data()?['totalrooms'];
        if (totalRoomsField is int) {
          setState(() {
            roomOptions = List<String>.generate(
                totalRoomsField, (index) => (index + 1).toString());
            selectedRoom = null;
          });
        } else if (totalRoomsField is String) {
          int totalRooms = int.tryParse(totalRoomsField) ?? 0;

          setState(() {
            roomOptions = List<String>.generate(
                totalRooms, (index) => (index + 1).toString());
            selectedRoom = null;
          });
        } else {
          setState(() {
            roomOptions = [];
            selectedRoom = null;
          });
        }
      }
    } catch (e) {
      // Handle errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching rooms : $e")),
      );
    }
  }

  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }
}*/
/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/loginscreen.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static final _registerformkey = GlobalKey<FormState>();

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController phonenumber = TextEditingController();
  final firestore = FirebaseFirestore.instance.collection('users');
  bool loading = false;
  FirebaseAuth _auth = FirebaseAuth.instance;

  String? selectedBlock;
  String? selectedRoom;
  List<String> roomOptions = [];

  @override
  void dispose() {
    email.dispose();
    firstname.dispose();
    lastname.dispose();
    username.dispose();
    phonenumber.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          child: Form(
            key: _registerformkey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heightspacer(40),
                Center(
                  child: Image.asset(
                    "assets/images/iustlogo.jpg",
                    height: 150.h,
                    width: 150.w,
                  ),
                ),
                heightspacer(30),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    "Register your account",
                    style: TextStyle(
                      fontSize: 20.sp,
                      color: const Color(0xff333333),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                heightspacer(25),
                Text(
                  "Username",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: username,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'please enter valid Username';
                    } else {
                      return null;
                    }
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: 'Enter your Username ',
                ),
                heightspacer(15),
                Text(
                  "First Name",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: firstname,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'please enter valid text';
                    } else {
                      return null;
                    }
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: 'Enter your First Name ',
                ),
                heightspacer(15),
                Text(
                  "Last Name",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: lastname,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'please enter valid text';
                    } else {
                      return null;
                    }
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: 'Enter your Last Name ',
                ),
                heightspacer(15),
                Text(
                  "Email",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: email,
                  validator: (value) {
                    if (value == null ||
                        !value.contains('@') ||
                        value.trim().isEmpty) {
                      return 'please enter valid Email';
                    } else {
                      return null;
                    }
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: 'Enter your Email ',
                ),
                heightspacer(15),
                Text(
                  "Password",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: password,
                  validator: (value) {
                    if (value == null) {
                      return 'please enter valid password';
                    } else {
                      return null;
                    }
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: 'Enter your Password ',
                ),
                heightspacer(15),
                Text(
                  "Phone Number",
                  style: TextStyle(fontSize: 15),
                ),
                CustomTextField(
                  controller: phonenumber,
                  validator: (value) {
                    if (value == null) {
                      return 'please enter valid phone number';
                    } else {
                      return null;
                    }
                  },
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                  ),
                  inputHint: 'Enter your Phone Number ',
                ),
                heightspacer(15),
                Row(
                  children: [
                    Container(
                      height: 50.h,
                      decoration: ShapeDecoration(
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(
                              width: 1, color: Color(0xff2e8b57)),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: Row(
                        children: [
                          widthspacer(20),
                          const Text("Block No."),
                          widthspacer(8),
                          StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('hosteldata')
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return Text('Error: ${snapshot.error}');
                              }

                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return CircularProgressIndicator();
                              }

                              // Extract block numbers from the document IDs
                              List<String> blockOptions =
                                  snapshot.data!.docs.map((doc) {
                                String docId = doc.id;
                                if (docId.startsWith('block_')) {
                                  return docId.substring(6); // Remove 'block_'
                                }
                                return docId; // Return the ID as is if it doesn't match the pattern
                              }).toList();

                              return DropdownButton<String>(
                                value: selectedBlock,
                                onChanged: (String? newValue) {
                                  setState(() {
                                    selectedBlock = newValue;
                                    selectedRoom = null;
                                    fetchRoomsForBlock(newValue!);
                                  });
                                },
                                items: blockOptions.map((String block) {
                                  return DropdownMenuItem<String>(
                                    value: block,
                                    child: Text(block),
                                  );
                                }).toList(),
                              );
                            },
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
                          borderRadius: BorderRadius.circular(14.r),
                        ),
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
                            items: roomOptions.map((String room) {
                              return DropdownMenuItem<String>(
                                value: room,
                                child: Text(room),
                              );
                            }).toList(),
                          ),
                          widthspacer(20),
                        ],
                      ),
                    ),
                  ],
                ),
                heightspacer(40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor:
                          MaterialStateProperty.all<Color>(Colors.green),
                    ),
                    onPressed: () {
                      if (_registerformkey.currentState!.validate()) {
                        register();
                      }
                    },
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            "Register",
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account?",
                      style: TextStyle(
                          color: const Color(0xff666666),
                          fontWeight: FontWeight.w500,
                          fontSize: 15.sp),
                    ),
                    TextButton(
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => Loginscreen()));
                        },
                        child: Text("Login",
                            style: TextStyle(
                                color: Colors.green,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700)))
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> register() async {
    if (_registerformkey.currentState!.validate()) {
      setState(() {
        loading = true;
      });
      _auth
          .createUserWithEmailAndPassword(
              email: email.text.toString().trim(),
              password: password.text.toString().trim())
          .then((value) {
        SessionController().userid = value.user!.uid.toString();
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
        "blocknumber": selectedBlock,
        "roomnumber": selectedRoom,
        "emailid": email.text.toString(),
        "profile": '',
        'role': 'student',
        "username": username.text.toString(),
        "firstname": firstname.text.toString(),
        "lastname": lastname.text.toString()
      }).then((value) {
        utilss().toastmessage("post added");
      }).onError((error, stacktrace) {
        utilss().toastmessage(error.toString());
      });
    }
  }

  void fetchRoomsForBlock(String block) async {
    setState(() {
      // Removed debug message for UI
    });
    try {
      var blockData = await FirebaseFirestore.instance
          .collection('hosteldata')
          .doc('block_$block')
          .get();

      if (blockData.exists) {
        var totalRoomsField = blockData.data()?['totalrooms'];
        if (totalRoomsField is int) {
          setState(() {
            roomOptions = List<String>.generate(
                totalRoomsField, (index) => (index + 1).toString());
            selectedRoom = null; // Reset selected room when block changes
          });
        } else if (totalRoomsField is String) {
          // Convert String to int if necessary
          int totalRooms = int.tryParse(totalRoomsField) ?? 0;
          setState(() {
            roomOptions = List<String>.generate(
                totalRooms, (index) => (index + 1).toString());
            selectedRoom = null; // Reset selected room when block changes
          });
        } else {
          setState(() {
            roomOptions = [];
            selectedRoom = null;
          });
        }
      } else {
        setState(() {
          roomOptions = [];
          selectedRoom = null;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching rooms: $e')),
      );
    }
  }
}*/

/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static final _registerformkey = GlobalKey<FormState>();

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController phonenumber = TextEditingController();
  final firestore = FirebaseFirestore.instance.collection('users');
  bool loading = false;
  FirebaseAuth _auth = FirebaseAuth.instance;

  String? selectedBlock;
  String? selectedRoom;
  List<String> blockOptions = ['1', '2'];
  List<String> roomOptionA = ['1', '2', '3'];
  List<String> roomOptionB = ['1', '2', '3'];
  @override
  void dispose() {
    email.dispose();
    firstname.dispose();
    lastname.dispose();
    username.dispose();
    phonenumber.dispose();
    super.dispose();
    password.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          child: Form(
              key: _registerformkey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heightspacer(40),
                  Center(
                    child: Image.asset(
                      "assets/images/iustlogo.jpg",
                      height: 150.h,
                      width: 150.w,
                    ),
                  ),
                  heightspacer(30),
                  Align(
                    alignment: Alignment.center,
                    child: Text(
                      "Register your account",
                      style: TextStyle(
                          fontSize: 20.sp,
                          color: const Color(0xff333333),
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  heightspacer(25),
                  Text(
                    "Username",
                    style: TextStyle(fontSize: 15),
                  ),
                  CustomTextField(
                    controller: username,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'please enter valid Username';
                      } else {
                        return null;
                      }
                    },
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                    inputHint: 'Enter your Username ',
                  ),
                  heightspacer(15),
                  Text(
                    "First Name",
                    style: TextStyle(fontSize: 15),
                  ),
                  CustomTextField(
                    controller: firstname,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'please enter valid text';
                      } else {
                        return null;
                      }
                    },
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                    inputHint: 'Enter your First Name ',
                  ),
                  heightspacer(15),
                  Text(
                    "Last Name",
                    style: TextStyle(fontSize: 15),
                  ),
                  CustomTextField(
                    controller: lastname,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'please enter valid text';
                      } else {
                        return null;
                      }
                    },
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                    inputHint: 'Enter your Last Name ',
                  ),
                  heightspacer(15),
                  Text(
                    "Email",
                    style: TextStyle(fontSize: 15),
                  ),
                  CustomTextField(
                    controller: email,
                    validator: (value) {
                      if (value == null ||
                          !value.contains('@') ||
                          value.trim().isEmpty) {
                        return 'please enter valid Email';
                      } else {
                        return null;
                      }
                    },
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                    inputHint: 'Enter your Email ',
                  ),
                  heightspacer(15),
                  Text(
                    "Password",
                    style: TextStyle(fontSize: 15),
                  ),
                  CustomTextField(
                    controller: password,
                    validator: (value) {
                      if (value == null) {
                        return 'please enter valid password';
                      } else {
                        return null;
                      }
                    },
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                    inputHint: 'Enter your Password ',
                  ),
                  heightspacer(15),
                  Text(
                    "Phone Number",
                    style: TextStyle(fontSize: 15),
                  ),
                  CustomTextField(
                    controller: phonenumber,
                    validator: (value) {
                      if (value == null) {
                        return 'please enter valid phone number';
                      } else {
                        return null;
                      }
                    },
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xffd1d8ff))),
                    inputHint: 'Enter your Phone Number ',
                  ),
                  heightspacer(15),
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
                              items: (selectedBlock == "1"
                                      ? roomOptionA
                                      : roomOptionB)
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
                  heightspacer(25),
                  Container(
                    width: double.maxFinite,
                    decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(14.r)),
                    height: 50.h,
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor:
                            WidgetStateProperty.all<Color>(Colors.green),
                      ),
                      onPressed: () {
                        if (_registerformkey.currentState!.validate()) {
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
                            "blocknumber": selectedBlock,
                            "roomnumber": selectedRoom,
                            "emailid": email.text.toString(),
                            "profile": '',
                            'role': 'student',
                            "username": username.text.toString(),
                            "firstname": firstname.text.toString(),
                            "lastname": lastname.text.toString()
                          }).then((value) {
                            utilss().toastmessage("post added");
                          }).onError((error, stacktrace) {
                            utilss().toastmessage(error.toString());
                          });
                        }
                      },
                      child: Center(
                        child: loading
                            ? CircularProgressIndicator(
                                strokeWidth: 3,
                                color: Colors.white,
                              )
                            : Text(
                                'Signup',
                                style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.sp),
                              ),
                      ),
                    ),
                  ),
                  heightspacer(10),
                ],
              )),
        ),
      ),
    );
  }
}
*/