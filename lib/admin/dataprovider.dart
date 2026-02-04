import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart' as firebase_storage;
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';

class DataController with ChangeNotifier {
  final blockcontroller = TextEditingController();
  final roomcontroller = TextEditingController();
  final ref = FirebaseFirestore.instance.collection('hosteldata');
  firebase_storage.FirebaseStorage storage =
      firebase_storage.FirebaseStorage.instance;

  Future<void> showblockDialogalert(BuildContext context, String name) {
    blockcontroller.text = name;
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              "Update blocks",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: blockcontroller,
                  )
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () {
                    ref.doc(SessionController().userid.toString()).update({
                      'totalblocks': blockcontroller.text.toString()
                    }).then((value) {
                      blockcontroller.clear();
                    });
                    Navigator.pop(context);
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(color: Colors.teal),
                  )),
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Cancel', style: TextStyle(color: Colors.teal)))
            ],
          );
        });
  }

  Future<void> showroomDialogalert1(BuildContext context, String name) {
    roomcontroller.text = name;
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              "Update Rooms",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: roomcontroller,
                  )
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () {
                    ref.doc(SessionController().userid.toString()).update({
                      'totalrooms': roomcontroller.text.toString()
                    }).then((value) {
                      roomcontroller.clear();
                    });
                    Navigator.pop(context);
                  },
                  child: Text(
                    'OK',
                    style: TextStyle(color: Colors.teal),
                  )),
              TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Cancel', style: TextStyle(color: Colors.teal)))
            ],
          );
        });
  }
}
