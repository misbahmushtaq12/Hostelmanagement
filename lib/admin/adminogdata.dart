import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class Ogdata extends StatefulWidget {
  const Ogdata({Key? key}) : super(key: key);

  @override
  State<Ogdata> createState() => _OgdataState();
}

class _OgdataState extends State<Ogdata> {
  List<TextEditingController> roomControllers = [];
  final blockcontroller = TextEditingController();
  //final blockupdatecontroller = TextEditingController(text: '');

  bool loading = false;
  final firehosteldata = FirebaseFirestore.instance.collection('hosteldata');

  @override
  void dispose() {
    blockcontroller.dispose();

    roomControllers.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Blocks & Rooms Management"),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: StreamBuilder<QuerySnapshot>(
            stream: firehosteldata.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                blockcontroller.text = snapshot.data!.docs.length.toString();
                return addBlocksWidget();
              } else {
                blockcontroller.text = snapshot.data!.docs.length.toString();
                return updateBlocksWidget(snapshot.data!);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget addBlocksWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          "Total blocks",
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500),
        ),
        CustomTextField(
          controller: blockcontroller,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter valid text';
            } else {
              return null;
            }
          },
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xffd1d8ff),
            ),
          ),
          inputHint: 'Enter total number of blocks',
        ),
        heightspacer(15),
        SizedBox(
          width: 150.w,
          height: 40.h,
          child: Custombutton(
              buttonText: "Add Blocks",
              onTap: () {
                addBlocks(int.parse(blockcontroller.text));
              }),
        ),
      ],
    );
  }

  Widget updateBlocksWidget(QuerySnapshot snapshot) {
    if (roomControllers.isEmpty ||
        roomControllers.length != snapshot.docs.length) {
      roomControllers.clear();
      for (int i = 0; i < snapshot.docs.length; i++) {
        roomControllers
            .add(TextEditingController(text: snapshot.docs[i]["totalrooms"]));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        heightspacer(50),
        Text(
          "Total blocks: ${snapshot.docs.length}",
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500),
        ),
        heightspacer(15),
        CustomTextField(
          controller: blockcontroller,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter valid text';
            } else {
              return null;
            }
          },
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xffd1d8ff),
            ),
          ),
          inputHint: 'Enter total number of blocks to update',
        ),
        heightspacer(15),
        SizedBox(
          width: 150.w,
          height: 40.h,
          child: Custombutton(
              buttonText: "Update Blocks",
              onTap: () {
                updateBlocks(snapshot);
              }),
        ),
        heightspacer(15),
        for (int i = 1; i <= snapshot.docs.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Block $i",
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(width: 20),
                Expanded(
                  child: CustomTextField(
                    controller: roomControllers.length > i - 1
                        ? roomControllers[i - 1]
                        : TextEditingController(),
                    onChanged: (value) {
                      roomControllers[i - 1].text = value;
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter valid text';
                      } else {
                        return null;
                      }
                    },
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xffd1d8ff),
                      ),
                    ),
                    inputHint: 'Enter total number of rooms for Block $i',
                  ),
                ),
                SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    navigateToCapacityScreen(snapshot.docs[i - 1].id);
                  },
                  child: Text(
                    "Enter Capacity",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(
          width: 150.w,
          height: 40.h,
          child: Custombutton(
              buttonText: "Update Rooms",
              onTap: () {
                updateRoomValues(snapshot);
              }),
        ),
      ],
    );
  }

  void addBlocks(int totalBlocks) {
    setState(() {
      loading = true;
    });

    roomControllers.clear();

    for (int i = 0; i < totalBlocks; i++) {
      roomControllers.add(TextEditingController());
    }

    List<Future<void>> futures = [];

    for (int i = 1; i <= totalBlocks; i++) {
      String blockDocumentId = 'block_$i';
      var blockDocRef = firehosteldata.doc(blockDocumentId);

      futures.add(blockDocRef.set({
        "block_number": i.toString(),
        "totalrooms": roomControllers[i - 1].text,
        "id": SessionController().userid,
        "totalblocks": blockcontroller.text
      }));
    }

    Future.wait(futures).then((_) {
      utilss().toastmessage("Blocks added successfully");
    }).catchError((error) {
      utilss().toastmessage("Error adding blocks: $error");
    }).whenComplete(() {
      setState(() {
        loading = false;
      });
    });
  }

  void updateBlocks(QuerySnapshot snapshot) {
    setState(() {
      loading = true;
    });

    int totalBlocks = int.parse(blockcontroller.text);
    List<Future<void>> futures = [];
    List<String> existingBlocks = snapshot.docs.map((doc) => doc.id).toList();
    // roomControllers.clear();
    // Add or update blocks
    for (int i = 0; i < totalBlocks; i++) {
      roomControllers.add(TextEditingController());
    }
    for (int i = 1; i <= totalBlocks; i++) {
      String blockDocumentId = 'block_$i';
      var blockDocRef = firehosteldata.doc(blockDocumentId);
      String rooms = roomControllers[i - 1].text;
      if (existingBlocks.contains(blockDocumentId)) {
        // Update existing blocks
        futures.add(blockDocRef.update({
          "totalrooms": rooms,
          "block_number": i.toString(),
          "totalblocks": blockcontroller.text
        }));
      } else {
        // Add new blocks
        futures.add(blockDocRef.set({
          "block_number": i.toString(),
          "totalrooms": rooms,
          "id": SessionController().userid,
          "totalblocks": blockcontroller.text
        }));
      }
    }

    // Delete old blocks
    for (int i = totalBlocks + 1; i <= snapshot.docs.length; i++) {
      String blockDocumentId = 'block_$i';
      var blockDocRef = firehosteldata.doc(blockDocumentId);
      futures.add(blockDocRef.delete());
    }

    Future.wait(futures).then((_) {
      utilss().toastmessage("Blocks updated successfully");
    }).catchError((error) {
      utilss().toastmessage("Error updating blocks: $error");
    }).whenComplete(() {
      setState(() {
        loading = false;
      });
    });
  }

  void updateRoomValues(QuerySnapshot snapshot) {
    setState(() {
      loading = true;
    });

    List<Future<void>> futures = [];

    for (int i = 0; i < roomControllers.length; i++) {
      String blockDocumentId = 'block_${i + 1}';
      var blockDocRef = firehosteldata.doc(blockDocumentId);

      String rooms = roomControllers[i].text;
      int totalRooms = int.parse(rooms);

      futures.add(blockDocRef.get().then((docSnapshot) {
        if (docSnapshot.exists) {
          Map<String, dynamic> updateData = {};

          Map<String, dynamic> existingData =
              docSnapshot.data()! as Map<String, dynamic>;

          for (int j = 1; j <= totalRooms; j++) {
            String roomField = 'room_${j}_capacity';
            String currentRoomField = 'room_${j}_currentcapacity';
            updateData[roomField] = existingData.containsKey(roomField)
                ? existingData[roomField]
                : '2';
            updateData[currentRoomField] =
                existingData.containsKey(currentRoomField)
                    ? existingData[currentRoomField]
                    : 0;
          }

          existingData.keys.forEach((key) {
            if (key.startsWith('room_') && !updateData.containsKey(key)) {
              updateData[key] = FieldValue.delete();
            }
          });

          updateData['totalrooms'] = rooms;
          futures.add(blockDocRef.update(updateData));
        }
      }));
    }

    Future.wait(futures).then((_) {
      utilss().toastmessage("Room values updated successfully");
    }).catchError((error) {
      utilss().toastmessage("Error updating room values: $error");
    }).whenComplete(() {
      setState(() {
        loading = false;
      });
    });
  }

  void navigateToCapacityScreen(String blockId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CapacityScreen(blockId: blockId),
      ),
    );
  }
}

class CapacityScreen extends StatefulWidget {
  final String blockId;
  const CapacityScreen({Key? key, required this.blockId}) : super(key: key);

  @override
  State<CapacityScreen> createState() => _CapacityScreenState();
}

class _CapacityScreenState extends State<CapacityScreen> {
  List<TextEditingController> capacityControllers = [];
  List<TextEditingController> currentCapacityControllers = [];

  final firehosteldata = FirebaseFirestore.instance.collection('hosteldata');

  @override
  void initState() {
    super.initState();
    fetchRoomData();
  }

  void fetchRoomData() async {
    DocumentSnapshot blockSnapshot =
        await firehosteldata.doc(widget.blockId).get();
    int totalRooms = int.parse(blockSnapshot['totalrooms']);

    setState(() {
      capacityControllers = List.generate(
        totalRooms,
        (index) => TextEditingController(
            text: blockSnapshot['room_${index + 1}_capacity'].toString()),
      );
      currentCapacityControllers = List.generate(
        totalRooms,
        (index) => TextEditingController(
            text:
                blockSnapshot['room_${index + 1}_currentcapacity'].toString()),
      );
    });
  }

  @override
  void dispose() {
    capacityControllers.forEach((controller) => controller.dispose());
    currentCapacityControllers.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Enter Room Capacities"),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            heightspacer(20),
            Expanded(
              child: ListView.builder(
                itemCount: capacityControllers.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Room ${index + 1} Capacity",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        CustomTextField(
                          controller: capacityControllers[index],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter valid capacity';
                            } else {
                              return null;
                            }
                          },
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xffd1d8ff),
                            ),
                          ),
                          inputHint: 'Enter capacity for Room ${index + 1}',
                        ),
                        heightspacer(10),
                        Text(
                          "Room ${index + 1} Current Capacity",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        CustomTextField(
                          controller: currentCapacityControllers[index],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter valid current capacity';
                            } else {
                              return null;
                            }
                          },
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xffd1d8ff),
                            ),
                          ),
                          inputHint:
                              'Enter current capacity for Room ${index + 1} ',
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: saveCapacities,
              child: Text("Save Capacities"),
            ),
          ],
        ),
      ),
    );
  }

  void saveCapacities() {
    List<Future<void>> futures = [];

    for (int i = 0; i < capacityControllers.length; i++) {
      String roomField = 'room_${i + 1}_capacity';
      String currentRoomField = 'room_${i + 1}_currentcapacity';
      int currentCapacity =
          int.tryParse(currentCapacityControllers[i].text) ?? 0;
      futures.add(firehosteldata.doc(widget.blockId).update({
        roomField: capacityControllers[i].text,
        // currentRoomField: currentCapacityControllers[i].text,
        currentRoomField: currentCapacity,
      }));
    }

    Future.wait(futures).then((_) {
      utilss().toastmessage("Capacities saved successfully");
      Navigator.pop(context);
    }).catchError((error) {
      utilss().toastmessage("Error saving capacities: $error");
    });
  }

  dynamic _convertToNumberOrString(String value) {
    // Try to convert to a number
    if (value.contains('.')) {
      return double.tryParse(value) ?? value; // Handle decimal numbers
    } else {
      return int.tryParse(value) ?? value; // Handle integer or keep as string
    }
  }
}
/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/custombutton.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/spacing.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:hostelmanagementapp/utils/utils.dart';

class Ogdata extends StatefulWidget {
  const Ogdata({Key? key}) : super(key: key);

  @override
  State<Ogdata> createState() => _OgdataState();
}

class _OgdataState extends State<Ogdata> {
  List<TextEditingController> roomControllers = [];
  final blockcontroller = TextEditingController();
  final blockupdatecontroller = TextEditingController(text: '');

  bool loading = false;
  final firehosteldata = FirebaseFirestore.instance.collection('hosteldata');

  @override
  void dispose() {
    blockcontroller.dispose();
    blockupdatecontroller.dispose();
    roomControllers.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          "Blocks & Rooms Management",
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: StreamBuilder<QuerySnapshot>(
            stream: firehosteldata.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                blockcontroller.text = snapshot.data!.docs.length.toString();
                return addBlocksWidget();
              } else {
                blockcontroller.text = snapshot.data!.docs.length.toString();
                return updateBlocksWidget(snapshot.data!);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget addBlocksWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          "Total blocks",
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500),
        ),
        CustomTextField(
          controller: blockcontroller,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter valid text';
            } else {
              return null;
            }
          },
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xffd1d8ff),
            ),
          ),
          inputHint: 'Enter total number of blocks',
        ),
        heightspacer(15),
        SizedBox(
          width: 150.w,
          height: 40.h,
          child: Custombutton(
              buttonText: "Add Blocks",
              onTap: () {
                addBlocks(int.parse(blockcontroller.text));
              }),
        ),
      ],
    );
  }

  Widget updateBlocksWidget(QuerySnapshot snapshot) {
    if (roomControllers.isEmpty ||
        roomControllers.length != snapshot.docs.length) {
      roomControllers.clear();
      for (int i = 0; i < snapshot.docs.length; i++) {
        roomControllers
            .add(TextEditingController(text: snapshot.docs[i]["totalrooms"]));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        heightspacer(50),
        Text(
          "Total blocks: ${snapshot.docs.length}",
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500),
        ),
        heightspacer(15),
        CustomTextField(
          controller: blockupdatecontroller,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter valid text';
            } else {
              return null;
            }
          },
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xffd1d8ff),
            ),
          ),
          inputHint: 'Enter total number of blocks to update',
        ),
        heightspacer(15),
        SizedBox(
          width: 150.w,
          height: 40.h,
          child: Custombutton(
              buttonText: "Update Blocks",
              onTap: () {
                updateBlocks(snapshot);
              }),
        ),
        heightspacer(15),
        for (int i = 1; i <= snapshot.docs.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Block $i",
                  style: TextStyle(fontSize: 15),
                ),
                SizedBox(width: 20),
                Expanded(
                  child: CustomTextField(
                    controller: roomControllers.length > i - 1
                        ? roomControllers[i - 1]
                        : TextEditingController(),
                    onChanged: (value) {
                      roomControllers[i - 1].text = value;
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter valid text';
                      } else {
                        return null;
                      }
                    },
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: Color(0xffd1d8ff),
                      ),
                    ),
                    inputHint: 'Enter total number of rooms for Block $i',
                  ),
                ),
                SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () {
                    navigateToCapacityScreen(snapshot.docs[i - 1].id);
                  },
                  child: Text(
                    "Enter Capacity",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(
          width: 150.w,
          height: 40.h,
          child: Custombutton(
              buttonText: "Update Rooms",
              onTap: () {
                updateRoomValues(snapshot);
              }),
        ),
      ],
    );
  }

  void addBlocks(int totalBlocks) {
    setState(() {
      loading = true;
    });

    roomControllers.clear();

    for (int i = 0; i < totalBlocks; i++) {
      roomControllers.add(TextEditingController());
    }

    List<Future<void>> futures = [];

    for (int i = 1; i <= totalBlocks; i++) {
      String blockDocumentId = 'block_$i';
      var blockDocRef = firehosteldata.doc(blockDocumentId);

      futures.add(blockDocRef.set({
        "block_number": i.toString(),
        "totalrooms": roomControllers[i - 1].text,
        "id": SessionController().userid,
      }));
    }

    Future.wait(futures).then((_) {
      utilss().toastmessage("Blocks added successfully");
    }).catchError((error) {
      utilss().toastmessage("Error adding blocks: $error");
    }).whenComplete(() {
      setState(() {
        loading = false;
      });
    });
  }

  void updateBlocks(QuerySnapshot snapshot) {
    setState(() {
      loading = true;
    });

    int totalBlocks = int.parse(blockupdatecontroller.text);
    List<Future<void>> futures = [];
    List<String> existingBlocks = snapshot.docs.map((doc) => doc.id).toList();
    // roomControllers.clear();
    // Add or update blocks
    for (int i = 0; i < totalBlocks; i++) {
      roomControllers.add(TextEditingController());
    }
    for (int i = 1; i <= totalBlocks; i++) {
      String blockDocumentId = 'block_$i';
      var blockDocRef = firehosteldata.doc(blockDocumentId);
      String rooms = roomControllers[i - 1].text;
      if (existingBlocks.contains(blockDocumentId)) {
        // Update existing blocks
        futures.add(blockDocRef.update({
          "totalrooms": rooms,
          "block_number": i.toString(),
        }));
      } else {
        // Add new blocks
        futures.add(blockDocRef.set({
          "block_number": i.toString(),
          "totalrooms": rooms,
          "id": SessionController().userid,
        }));
      }
    }

    // Delete old blocks
    for (int i = totalBlocks + 1; i <= snapshot.docs.length; i++) {
      String blockDocumentId = 'block_$i';
      var blockDocRef = firehosteldata.doc(blockDocumentId);
      futures.add(blockDocRef.delete());
    }

    Future.wait(futures).then((_) {
      utilss().toastmessage("Blocks updated successfully");
    }).catchError((error) {
      utilss().toastmessage("Error updating blocks: $error");
    }).whenComplete(() {
      setState(() {
        loading = false;
      });
    });
  }

  void updateRoomValues(QuerySnapshot snapshot) {
    setState(() {
      loading = true;
    });

    List<Future<void>> futures = [];

    for (int i = 0; i < roomControllers.length; i++) {
      String blockDocumentId = 'block_${i + 1}';
      var blockDocRef = firehosteldata.doc(blockDocumentId);

      String rooms = roomControllers[i].text;
      int totalRooms = int.parse(rooms);

      futures.add(blockDocRef.get().then((docSnapshot) {
        if (docSnapshot.exists) {
          Map<String, dynamic> updateData = {};

          Map<String, dynamic> existingData =
              docSnapshot.data()! as Map<String, dynamic>;

          for (int j = 1; j <= totalRooms; j++) {
            String roomField = 'room_${j}_capacity';
            String currentRoomField = 'room_${j}_currentcapacity';
            updateData[roomField] = existingData.containsKey(roomField)
                ? existingData[roomField]
                : '2';
            updateData[currentRoomField] =
                existingData.containsKey(currentRoomField)
                    ? existingData[currentRoomField]
                    : '0';
          }

          existingData.keys.forEach((key) {
            if (key.startsWith('room_') && !updateData.containsKey(key)) {
              updateData[key] = FieldValue.delete();
            }
          });

          updateData['totalrooms'] = rooms;
          futures.add(blockDocRef.update(updateData));
        }
      }));
    }

    Future.wait(futures).then((_) {
      utilss().toastmessage("Room values updated successfully");
    }).catchError((error) {
      utilss().toastmessage("Error updating room values: $error");
    }).whenComplete(() {
      setState(() {
        loading = false;
      });
    });
  }

  void navigateToCapacityScreen(String blockId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CapacityScreen(blockId: blockId),
      ),
    );
  }
}

class CapacityScreen extends StatefulWidget {
  final String blockId;
  const CapacityScreen({Key? key, required this.blockId}) : super(key: key);

  @override
  State<CapacityScreen> createState() => _CapacityScreenState();
}

class _CapacityScreenState extends State<CapacityScreen> {
  List<TextEditingController> capacityControllers = [];
  List<TextEditingController> currentCapacityControllers = [];

  final firehosteldata = FirebaseFirestore.instance.collection('hosteldata');

  @override
  void initState() {
    super.initState();
    fetchRoomData();
  }

  void fetchRoomData() async {
    DocumentSnapshot blockSnapshot =
        await firehosteldata.doc(widget.blockId).get();
    int totalRooms = int.parse(blockSnapshot['totalrooms']);

    setState(() {
      capacityControllers = List.generate(
        totalRooms,
        (index) => TextEditingController(
            text: blockSnapshot['room_${index + 1}_capacity']),
      );
      currentCapacityControllers = List.generate(
        totalRooms,
        (index) => TextEditingController(
            text: blockSnapshot['room_${index + 1}_currentcapacity']),
      );
    });
  }

  @override
  void dispose() {
    capacityControllers.forEach((controller) => controller.dispose());
    currentCapacityControllers.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Enter Room Capacities"),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            heightspacer(20),
            Expanded(
              child: ListView.builder(
                itemCount: capacityControllers.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Room ${index + 1} Capacity",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        CustomTextField(
                          controller: capacityControllers[index],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter valid capacity';
                            } else {
                              return null;
                            }
                          },
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xffd1d8ff),
                            ),
                          ),
                          inputHint: 'Enter capacity for Room ${index + 1}',
                        ),
                        heightspacer(10),
                        Text(
                          "Room ${index + 1} Current Capacity",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        CustomTextField(
                          controller: currentCapacityControllers[index],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter valid current capacity';
                            } else {
                              return null;
                            }
                          },
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xffd1d8ff),
                            ),
                          ),
                          inputHint:
                              'Enter current capacity for Room ${index + 1} ',
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: saveCapacities,
              child: Text("Save Capacities"),
            ),
          ],
        ),
      ),
    );
  }

  void saveCapacities() {
    List<Future<void>> futures = [];

    for (int i = 0; i < capacityControllers.length; i++) {
      String roomField = 'room_${i + 1}_capacity';
      String currentRoomField = 'room_${i + 1}_currentcapacity';
      futures.add(firehosteldata.doc(widget.blockId).update({
        roomField: capacityControllers[i].text,
        currentRoomField: currentCapacityControllers[i].text,
      }));
    }

    Future.wait(futures).then((_) {
      utilss().toastmessage("Capacities saved successfully");
      Navigator.pop(context);
    }).catchError((error) {
      utilss().toastmessage("Error saving capacities: $error");
    });
  }
}*/