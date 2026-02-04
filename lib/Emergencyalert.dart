/*import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/helperemergency.dart';

class AlertNotifications extends StatelessWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notification Service',
      theme: ThemeData(primarySwatch: Colors.blue),
      navigatorKey: navigatorKey,
      home: Emergencynotify(),
    );
  }
}

class Emergencynotify extends StatefulWidget {
  @override
  _EmergencynotifyState createState() => _EmergencynotifyState();
}

class _EmergencynotifyState extends State<Emergencynotify> {
  final NotificationService _notificationService = NotificationService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeNotificationService();
  }

  Future<void> _initializeNotificationService() async {
    await _notificationService.requestNotificationPermission();
    _notificationService.initLocalNotifications(context);
    _notificationService.firebaseInit(context);
    _notificationService.subscribeToTopic();
  }

  void _showNotification() {
    String title = _titleController.text;
    String body = _bodyController.text;

    if (title.isNotEmpty && body.isNotEmpty) {
      _notificationService.showNotification(
          title: title, body: body, context: context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter both title and body")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Notification Service')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Notification Title',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.0),
            TextField(
              controller: _bodyController,
              decoration: InputDecoration(
                labelText: 'Notification Body',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _showNotification,
              child: Text('Show Notification'),
            ),
            SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: () {
                AlertNotifications.navigatorKey.currentState?.push(
                  MaterialPageRoute(builder: (context) => SecondScreen()),
                );
              },
              child: Text('Go to Second Screen'),
            ),
          ],
        ),
      ),
    );
  }
}

class SecondScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Second Screen')),
      body: Center(
        child: Text('This is the second screen.'),
      ),
    );
  }
}
*/