import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:sana3ti/acceuil.dart';
import 'package:sana3ti/theme.dart';
import 'package:sana3ti/auth/login.dart';
import 'package:sana3ti/providers/auth_provider.dart';
import 'package:sana3ti/providers/demande_provider.dart';
import 'package:sana3ti/services/api_service.dart';

// Declare the plugin instance globally
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

/// Background handler for Firebase messages. Must be a top-level function.
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Delegate to our notification service to show a native notification
  await showBackgroundNotification(
    message.data,
    message.notification,
  );
}

/// Initialize Firebase, local notifications and FCM token registration.
Future<void> initNotifications(BuildContext context) async {
  // Initialize flutter_local_notifications
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  final DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );

  final InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) async {
      print('Notification tapped: ${notificationResponse.payload}');
    },
  );

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Request permissions for notifications
  if (Platform.isIOS) {
    try {
      await messaging.requestPermission();
    } catch (_) {}
  } else if (Platform.isAndroid) {
    var status = await Permission.notification.status;
    if (status.isDenied) {
      if (await Permission.notification.request().isGranted) {
        print("Notification permission granted.");
      } else {
        print("Notification permission denied by user.");
      }
    }
  }

  // Get FCM token and send to server
  final token = await messaging.getToken();
  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.ouvrier;
    if (user != null && authProvider.accessToken != null) {
      final api = ApiService(context: context);
      try {
        await api.post(
          '/api/ouvriers/${user.id}/update_fcm_token/',
          {'fcm_token': newToken},
          token: authProvider.accessToken,
        );
      } catch (_) {}
    }
  });

  final authProvider = Provider.of<AuthProvider>(context, listen: false);
  if (token != null) {
    final api = ApiService(context: context);
    final user = authProvider.ouvrier;
    if (user != null && authProvider.accessToken != null) {
      try {
        await api.post(
          '/api/ouvriers/${user.id}/update_fcm_token/',
          {'fcm_token': token},
          token: authProvider.accessToken,
        );
      } catch (_) {}
    }
  }

  // Handle foreground messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    print('FCM foreground message: ${notification?.title} - ${notification?.body}');

    await _showLocalNotificationWithPlugin(
      notification?.title ?? 'Notification',
      notification?.body ?? '',
      data,
    );
  });
}

/// Show notifications using flutter_local_notifications
Future<void> _showLocalNotificationWithPlugin(
  String title,
  String body,
  Map<String, dynamic> data,
) async {
  const AndroidNotificationDetails androidNotificationDetails =
      AndroidNotificationDetails(
    'sana3ti_channel_id',
    'Sana3ti Notifications',
    channelDescription: 'Notifications for Sana3ti app',
    importance: Importance.max,
    priority: Priority.high,
    sound: RawResourceAndroidNotificationSound('nokia_3310'),
    playSound: true,
    enableVibration: true,
  );
  const DarwinNotificationDetails iosNotificationDetails =
      DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );
  const NotificationDetails notificationDetails = NotificationDetails(
    android: androidNotificationDetails,
    iOS: iosNotificationDetails,
  );

  await flutterLocalNotificationsPlugin.show(
    0,
    title,
    body,
    notificationDetails,
    payload: jsonEncode(data),
  );
}

/// This method is intended to be called from the FCM background handler
Future<void> showBackgroundNotification(
  Map<String, dynamic>? data,
  RemoteNotification? notification,
) async {
  final title = notification?.title ?? data?['title'] ?? 'Notification';
  final body = notification?.body ?? data?['body'] ?? '';
  print('Background notification: $title - $body');

  await _showLocalNotificationWithPlugin(
    title,
    body,
    data ?? {},
  );
}

/// Displays a test notification using flutter_local_notifications.
Future<void> showTestNotification() async {
  await _showLocalNotificationWithPlugin(
    'Test Notification',
    'This is a test notification from Sana3ti app.',
    {'test_data': 'This is a test payload'},
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => AuthProvider()..loadAuthData(),
        ),
        ChangeNotifierProvider(
          create: (context) => DemandeProvider(context: context),
        ),
      ],
      child: MaterialApp(
        title: 'Sana3ti App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            if (authProvider.isLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            } else if (authProvider.isAuthenticated) {
              return const AcceuilPage();
            } else {
              return LoginPage();
            }
          },
        ),
      ),
    );
  }
}
