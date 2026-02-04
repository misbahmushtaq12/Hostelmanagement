import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';
import 'package:image_picker/image_picker.dart';

class adminprofilecontroller with ChangeNotifier {
  final usernameController = TextEditingController();
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final userRef = FirebaseFirestore.instance.collection('users');
  final ref = FirebaseFirestore.instance.collection('staff');
  firebase_storage.FirebaseStorage storage =
      firebase_storage.FirebaseStorage.instance;
  final picker = ImagePicker();
  File? _image;
  File? get image => _image;

  bool _loading = false;
  bool get loading => _loading;
  setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  Future getImageGallery() async {
    final pickedFile =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      _image = File(pickedFile.path);
      notifyListeners();
    } else {
      print("No image picked");
    }
  }

  Future getImageCamera() async {
    final pickedFile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (pickedFile != null) {
      _image = File(pickedFile.path);
      notifyListeners();
    } else {
      print("No image picked");
    }
  }

  void pickImage(context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Container(
            height: 120,
            child: Column(
              children: [
                ListTile(
                  onTap: () async {
                    await getImageCamera();
                    uploadImage(context);
                    Navigator.pop(context);
                  },
                  leading: Icon(Icons.camera),
                  title: Text("Camera"),
                ),
                ListTile(
                  onTap: () async {
                    await getImageGallery();
                    Navigator.pop(context);
                    uploadImage(context);
                  },
                  leading: Icon(Icons.image),
                  title: Text("Gallery"),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> uploadImage(BuildContext context) async {
    setLoading(true);
    try {
      DocumentSnapshot userDoc =
          await ref.doc(SessionController().userid.toString()).get();
      String? previousPhotoUrl = userDoc.get('profile');
      if (previousPhotoUrl != null && previousPhotoUrl.isNotEmpty) {
        await firebase_storage.FirebaseStorage.instance
            .refFromURL(previousPhotoUrl)
            .delete();
      }

      firebase_storage.Reference storageref = firebase_storage
          .FirebaseStorage.instance
          .ref('/profileImage' + SessionController().userid.toString());
      firebase_storage.UploadTask uploadTask =
          storageref.putFile(File(image!.path).absolute);

      // final uploadTask = storageRef.putFile(File(image!.path).absolute);
      await uploadTask;
      final newUrl = await storageref.getDownloadURL();
      await ref
          .doc(SessionController().userid.toString())
          .update({'profile': newUrl.toString()});
      utilss().toastmessage("Profile updated");
      _image = null;
    } catch (e) {
      utilss().toastmessage(e.toString());
    } finally {
      setLoading(false);
      _image = null;
    }
  }

  Future<void> deleteProfileImage(BuildContext context) async {
    setLoading(true);
    try {
      // Get the current photo URL from Firestore
      DocumentSnapshot userDoc =
          await ref.doc(SessionController().userid.toString()).get();
      String? photoUrl = userDoc.get('profile');

      // Delete the photo from Firebase Storage
      if (photoUrl != null && photoUrl.isNotEmpty) {
        await firebase_storage.FirebaseStorage.instance
            .refFromURL(photoUrl)
            .delete();
      }

      // Update Firestore to remove the photo URL
      await ref
          .doc(SessionController().userid.toString())
          .update({'profile': ''});

      utilss().toastmessage("Profile picture removed");
    } catch (e) {
      utilss().toastmessage(e.toString());
    } finally {
      setLoading(false);
      notifyListeners();
    }
  }

  Future<void> showUserNameDialogAlert(
      BuildContext context, String name) async {
    usernameController.text = name;
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "Update Username",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: usernameController),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  final userId = SessionController().userid;
                  await ref
                      .doc(userId)
                      .update({'username': usernameController.text});
                  await ref
                      .doc(userId)
                      .update({'username': usernameController.text});
                  utilss().toastmessage("Username updated");
                } catch (e) {
                  utilss().toastmessage(e.toString());
                } finally {
                  usernameController.clear();
                  Navigator.pop(context);
                }
              },
              child: Text(
                'OK',
                style: TextStyle(color: Colors.green),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel', style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }

  Future<void> showNameDialogAlert(BuildContext context, String name) async {
    nameController.text = name;
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "Update Name",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: nameController),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  final userId = SessionController().userid;
                  await ref
                      .doc(userId)
                      .update({'firstname': nameController.text});
                  await userRef
                      .doc(userId)
                      .update({'firstname': nameController.text});
                  utilss().toastmessage("Name updated");
                } catch (e) {
                  utilss().toastmessage(e.toString());
                } finally {
                  nameController.clear();
                  Navigator.pop(context);
                }
              },
              child: Text(
                'OK',
                style: TextStyle(color: Colors.green),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel', style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }

  Future<void> showLastNameDialogAlert(
      BuildContext context, String name) async {
    lastNameController.text = name;
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "Update Lastname",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: lastNameController),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  final userId = SessionController().userid;
                  await ref
                      .doc(userId)
                      .update({'lastname': lastNameController.text});
                  await userRef
                      .doc(userId)
                      .update({'lastname': lastNameController.text});
                  utilss().toastmessage("Lastname updated");
                } catch (e) {
                  utilss().toastmessage(e.toString());
                } finally {
                  lastNameController.clear();
                  Navigator.pop(context);
                }
              },
              child: Text(
                'OK',
                style: TextStyle(color: Colors.green),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancel', style: TextStyle(color: Colors.green)),
            ),
          ],
        );
      },
    );
  }
}

/*import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';
import 'package:image_picker/image_picker.dart';

class adminprofilecontroller with ChangeNotifier {
  final usernamecontroller = TextEditingController();
  final namecontroller = TextEditingController();
  final lastnamecontroller = TextEditingController();
  final ref = FirebaseFirestore.instance.collection('users');
    final userref = FirebaseFirestore.instance.collection('staff');
  firebase_storage.FirebaseStorage storage =
      firebase_storage.FirebaseStorage.instance;
  final picker = ImagePicker();
  File? _image;
  File? get image => _image;

  bool _loading = false;
  bool get loading => _loading;
  setloading(bool value) {
    _loading = value;
    notifyListeners();
  }

  Future getImageGallery() async {
    final pickedfile =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (pickedfile != null) {
      _image = File(pickedfile.path);
      notifyListeners();
    } else {
      print("no image picked");
    }
  }

  Future getImageCamera() async {
    final pickedfile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 80);

    if (pickedfile != null) {
      _image = File(pickedfile.path);
      notifyListeners();
    } else {
      print("no image picked");
    }
  }

  void pickImage(context) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Container(
              height: 120,
              child: Column(
                children: [
                  ListTile(
                    onTap: () async {
                      await getImageCamera();
                      uploadimage(context);
                      Navigator.pop(context);
                    },
                    leading: Icon(Icons.camera),
                    title: Text("Camera"),
                  ),
                  ListTile(
                    onTap: () async {
                      await getImageGallery();
                      Navigator.pop(context);
                      uploadimage(context);
                    },
                    leading: Icon(Icons.image),
                    title: Text("Gallery"),
                  )
                ],
              ),
            ),
          );
        });
  }

  void uploadimage(BuildContext context) async {
    setloading(true);
    firebase_storage.Reference storageref = firebase_storage
        .FirebaseStorage.instance
        .ref('/profileImage' + SessionController().userid.toString());
    firebase_storage.UploadTask uploadtask =
        storageref.putFile(File(image!.path).absolute);
    //await Future.value(uploadtask);
    await uploadtask;
    final newurl = await storageref.getDownloadURL();
    ref
        .doc(SessionController().userid.toString())
        .update({'profile': newurl.toString()}).then((value) {
      utilss().toastmessage("profile updated");
      setloading(false);
      _image = null;
    }).onError((error, StackTrace) {
      setloading(false);
      utilss().toastmessage(error.toString());
    });
  }

  Future<void> showUserNameDialogalert(BuildContext context, String name) {
    usernamecontroller.text = name;
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              "Update Username",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: usernamecontroller,
                  )
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () {
                     userref.doc(SessionController().userid.toString()).update({
                      'username': usernamecontroller.text.toString()
                    }).then((value) {
                      usernamecontroller.clear();
                    });
                    ref.doc(SessionController().userid.toString()).update({
                      'username': usernamecontroller.text.toString()
                    }).then((value) {
                      usernamecontroller.clear();
                    });
                    Navigator.pop(context);
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(color: Colors.green),
                  )),
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Cancel', style: TextStyle(color: Colors.green)))
            ],
          );
        });
  }

  Future<void> showUserNameDialogalert1(BuildContext context, String name) {
    namecontroller.text = name;
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              "Update name",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: namecontroller,
                  )
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () {
                     userref.doc(SessionController().userid.toString()).update({
                      'firstname': namecontroller.text.toString()
                    }).then((value) {
                      namecontroller.clear();
                    });
                    ref.doc(SessionController().userid.toString()).update({
                      'firstname': namecontroller.text.toString()
                    }).then((value) {
                      namecontroller.clear();
                    });
                    Navigator.pop(context);
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(color: Colors.green),
                  )),
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Cancel', style: TextStyle(color: Colors.green)))
            ],
          );
        });
  }

  Future<void> showUserNameDialogalert2(BuildContext context, String name) {
    lastnamecontroller.text = name;
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              "Update Lastname",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: lastnamecontroller,
                  )
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () {
                      userref.doc(SessionController().userid.toString()).update({
                      'lastname': lastnamecontroller.text.toString()
                    }).then((value) {
                      lastnamecontroller.clear();
                    });
                    ref.doc(SessionController().userid.toString()).update({
                      'lastname': lastnamecontroller.text.toString()
                    }).then((value) {
                      lastnamecontroller.clear();
                    });
                    Navigator.pop(context);
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(color: Colors.green),
                  )),
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Cancel', style: TextStyle(color: Colors.green)))
            ],
          );
        });
  }
}
*/