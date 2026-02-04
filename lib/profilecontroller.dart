import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController with ChangeNotifier {
  final usernamecontroller = TextEditingController();
  final namecontroller = TextEditingController();
  final lastnamecontroller = TextEditingController();
  final ref = FirebaseFirestore.instance.collection('users');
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
      print("No image picked");
    }
  }

  Future getImageCamera() async {
    final pickedfile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 80);

    if (pickedfile != null) {
      _image = File(pickedfile.path);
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
                      Navigator.pop(context);
                      uploadImage(context);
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
        });
  }

  Future<void> uploadImage(BuildContext context) async {
    setloading(true);

    try {
      // Get the previous photo URL from Firestore
      DocumentSnapshot userDoc =
          await ref.doc(SessionController().userid.toString()).get();
      String? previousPhotoUrl = userDoc.get('profile');

      // Delete the previous photo from Firebase Storage
      if (previousPhotoUrl != null && previousPhotoUrl.isNotEmpty) {
        await firebase_storage.FirebaseStorage.instance
            .refFromURL(previousPhotoUrl)
            .delete();
      }

      // Upload the new photo to Firebase Storage
      firebase_storage.Reference storageref = firebase_storage
          .FirebaseStorage.instance
          .ref('/profileImage' + SessionController().userid.toString());
      firebase_storage.UploadTask uploadtask =
          storageref.putFile(File(image!.path).absolute);
      await uploadtask;
      final newurl = await storageref.getDownloadURL();

      // Update Firestore with the new photo URL
      await ref
          .doc(SessionController().userid.toString())
          .update({'profile': newurl.toString()});

      utilss().toastmessage("Profile updated");
    } catch (e) {
      utilss().toastmessage(e.toString());
    } finally {
      setloading(false);
      _image = null;
    }
  }

  Future<void> deleteProfileImage(BuildContext context) async {
    setloading(true);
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
      setloading(false);
      notifyListeners();
    }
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
/*import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController with ChangeNotifier {
  final usernamecontroller = TextEditingController();
  final namecontroller = TextEditingController();
  final lastnamecontroller = TextEditingController();
  final ref = FirebaseFirestore.instance.collection('users');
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
      print("No image picked");
    }
  }

  Future getImageCamera() async {
    final pickedfile =
        await picker.pickImage(source: ImageSource.camera, imageQuality: 80);

    if (pickedfile != null) {
      _image = File(pickedfile.path);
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
                      Navigator.pop(context);
                      uploadImage(context);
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
        });
  }

  Future<void> uploadImage(BuildContext context) async {
    setloading(true);

    try {
      // Get the previous photo URL from Firestore
      DocumentSnapshot userDoc =
          await ref.doc(SessionController().userid.toString()).get();
      String? previousPhotoUrl = userDoc.get('profile');

      // Delete the previous photo from Firebase Storage
      if (previousPhotoUrl != null && previousPhotoUrl.isNotEmpty) {
        await firebase_storage.FirebaseStorage.instance
            .refFromURL(previousPhotoUrl)
            .delete();
      }

      // Upload the new photo to Firebase Storage
      firebase_storage.Reference storageref = firebase_storage
          .FirebaseStorage.instance
          .ref('/profileImage' + SessionController().userid.toString());
      firebase_storage.UploadTask uploadtask =
          storageref.putFile(File(image!.path).absolute);
      await uploadtask;
      final newurl = await storageref.getDownloadURL();

      // Update Firestore with the new photo URL
      await ref
          .doc(SessionController().userid.toString())
          .update({'profile': newurl.toString()});

      utilss().toastmessage("Profile updated");
    } catch (e) {
      utilss().toastmessage(e.toString());
    } finally {
      setloading(false);
      _image = null;
    }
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
}*/