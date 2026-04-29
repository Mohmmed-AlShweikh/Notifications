import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:notifications/chat_page.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> sendNotification(String userId) async {
  var response = await http.post(
    Uri.parse("https://onesignal.com/api/v1/notifications"),
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Authorization":
          "os_v2_app_s2tgowziongjrpenwlffuekhm4ovjlg4nrkeulnfbz6i7mzdxp55qhygzztc4jhiz5yuhbsiwgt6artt3psfxe2yzty3yeqx7x5v33y",
    },
    body: jsonEncode({
      "app_id": "96a6675b-2873-4c98-bc8d-b2ca5a114767",
      "include_player_ids": [OneSignal.User.pushSubscription.id],
      "headings": {"en": "Button Pressed"},
      "contents": {"en": "You clicked the button 🚀"},
    }),
  );

  print(response.body);
}

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  OneSignal.initialize("96a6675b-2873-4c98-bc8d-b2ca5a114767");

  OneSignal.Notifications.requestPermission(true);
  OneSignal.Notifications.addForegroundWillDisplayListener((event) {
    event.notification.display();
  });
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'chat_channel_id',
    'Chat Notifications',
    description: 'Notifications like WhatsApp chats',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );
  // طلب إذن (Android 13+)
  final androidPlugin = notificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  await androidPlugin?.requestNotificationsPermission();
  await androidPlugin?.createNotificationChannel(channel);

  // init
  const initSettings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );

  await notificationsPlugin.initialize(
    settings: initSettings,
    onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    onDidReceiveNotificationResponse: (response) {
      handleAction(response);
    },
  );

  runApp(HomePage());
}

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  handleAction(response);
}

void handleAction(NotificationResponse response) {
  final actionId = response.actionId;
  final payload = response.payload;

  if (actionId == 'open' || payload == 'chat_page') {
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const ChatPage()),
    );
  }

  if (actionId == 'delete') {
    notificationsPlugin.cancel(id: 5);
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      home: Scaffold(
        appBar: AppBar(title: const Text("System")),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: showChatNotification,
              child: const Text("📩 إرسال إشعار"),
            ),
            ElevatedButton(
              onPressed: () async {
                await sendNotification(
                  OneSignal.User.pushSubscription.id ?? "",
                );
              },
              child: Text("Send Notification"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> showChatNotification() async {
    await notificationsPlugin.show(
      id: 5,
      title: "رسالة جديدة",
      body: "لديك رسالة جديدة من أحمد",
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'chat_channel_id',
          'Chat Notifications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          icon: '@mipmap/ic_launcher',
          actions: <AndroidNotificationAction>[
            AndroidNotificationAction('open', 'فتح'),
            AndroidNotificationAction('delete', 'حذف'),
          ],
        ),
      ),
      payload: "chat_page",
    );
  }
}
