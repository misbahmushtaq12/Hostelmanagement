/*import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FirebaseMessaging messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Initialize notifications
  Future<void> initNotification(BuildContext context) async {
    // Request notification permissions
    await requestNotificationPermission();

    // Initialize local notifications
    initLocalNotifications(context);

    // Initialize Firebase messaging
    firebaseInit(context);

    // Subscribe to a topic (optional, for example: 'students')
    subscribeToTopic();
  }

  // Request notification permission
  Future<void> requestNotificationPermission() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print("User granted permission");
    } else {
      print("User denied permission");
    }
  }

  // Initialize local notifications
  void initLocalNotifications(BuildContext context) async {
    var androidInitializationSettings =
        const AndroidInitializationSettings('@mipmap/ic_launcher');
    var initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse: (payload) {
      // Handle notification response
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Notification tapped: $payload")),
      );
    });
  }

  // Initialize Firebase Messaging
  void firebaseInit(BuildContext context) {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      showNotification(
        title: message.notification?.title ?? "Notification",
        body: message.notification?.body ?? "You have a new message",
        context: context,
      );
    });

    // Handle background and terminated messages
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      // Handle when a notification is tapped and the app is opened
      print("Notification clicked, app opened: ${message.notification?.title}");
    });
  }

  // Show local notification
  Future<void> showNotification({
    required String title,
    required String body,
    required BuildContext context,
  }) async {
    var androidChannel = AndroidNotificationChannel(
      Random.secure().nextInt(1000).toString(),
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    var androidDetails = AndroidNotificationDetails(
      androidChannel.id,
      androidChannel.name,
      channelDescription: androidChannel.description,
      importance: Importance.high,
      priority: Priority.high,
    );

    var notificationDetails = NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      notificationDetails,
    );

    // Show a SnackBar as an example of displaying the notification in-app
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$title: $body")),
    );
  }

  // Subscribe to a topic
  void subscribeToTopic() async {
    const String topic = 'students'; // Topic name
    await messaging.subscribeToTopic(topic);
  }
}

// Handle background and terminated state notifications
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling background message: ${message.messageId}");
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Register background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('FCM Notifications'),
        ),
        body: Center(
          child: Text('Flutter FCM Notifications Example'),
        ),
      ),
    );
  }
}
*/