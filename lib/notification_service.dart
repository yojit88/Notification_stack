import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebaseapp/log.dart';
import 'package:firebaseapp/shared_pref.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  static final _messaging = FirebaseMessaging.instance;
  static bool _isInitialized = false;

  Future<void> initNotification() async {
    if (_isInitialized) return;

    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@drawable/ic_notification_icon');

    const DarwinInitializationSettings initializationSettingsIos = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(android: initializationSettingsAndroid, iOS: initializationSettingsIos),
      onDidReceiveNotificationResponse: (response) {
        logger.f(response.data);
      },
    );
  }

  NotificationDetails notificationDetailsChannel_1() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        "daily_channel_id_1",
        "Daily Notifications Channel 1",
        channelDescription: "Daily Notification Channel 1",
        importance: Importance.max,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  // Future<NotificationDetails> notificationDetailsChannel_2() async {
  //   List<ActiveNotification>? activeNotifications = await _flutterLocalNotificationsPlugin
  //       .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
  //       ?.getActiveNotifications();
  //
  //   if (activeNotifications != null) {
  //     for (var n in activeNotifications) {
  //       print("======= Active Notification =======");
  //       print("ID: ${n.id}");
  //       print("Channel ID: ${n.channelId}");
  //       print("Group key: ${n.groupKey}");
  //       print("Tag: ${n.tag}");
  //       print("Title: ${n.title}");
  //       print("Body: ${n.body}");
  //       print("Payload: ${n.payload}");
  //       print("==================================");
  //     }
  //   }
  //
  //   List<String> lines = activeNotifications!.map((e) => e.title.toString()).toList();
  //   logger.e(lines);
  //   InboxStyleInformation inboxStyleInformation = InboxStyleInformation(
  //     lines,
  //     contentTitle: "${activeNotifications.length - 1} contentTitle Updates",
  //     summaryText: "${activeNotifications.length - 1} summaryText Updates",
  //   );
  //   return NotificationDetails(
  //     android: AndroidNotificationDetails(
  //       "daily_channel_id_2",
  //       "Daily Notifications Channel 2",
  //       channelDescription: "Daily Notification Channel 2",
  //       styleInformation: inboxStyleInformation,
  //       setAsGroupSummary: true,
  //       groupKey: "56",
  //       importance: Importance.max,
  //       // No sound, no popup
  //       priority: Priority.max, // No sound, no popup
  //     ),
  //     iOS: DarwinNotificationDetails(),
  //   );
  // }
  Future<void> showNotificationChannel_2({int id = 0, String? title, String? body, required String grpId}) async {
    List<String>? notiList = SharedPreferencesClass.getStringList(grpId);

    if (notiList!.length > 1) {
      int id = int.parse(notiList[notiList.length - 2]);
      await _flutterLocalNotificationsPlugin.cancel(int.parse(notiList[notiList.length - 2]));
      logger.w(
        "Notification Cleared\n"
        "ID - $id",
      );
    }

    // 1. Show the INDIVIDUAL notification first
    final individualDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        "daily_channel_id_$grpId",
        "Daily Notifications Channel $grpId",
        channelDescription: "Daily Notification Channel $grpId",
        importance: Importance.max,
        priority: Priority.max,
        groupKey: grpId, // Vital: must match the summary's groupKey
      ),
      iOS: const DarwinNotificationDetails(),
    );

    // Show the individual message
    // await _flutterLocalNotificationsPlugin.show(
    //   id,
    //   title,
    //   body,
    //   individualDetails,
    // );

    // 2. Fetch Active Notifications to build the Summary
    final androidPlugin = _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      final List<ActiveNotification>? activeNotifications = await androidPlugin.getActiveNotifications();

      if (activeNotifications != null) {
        // Filter notifications that belong to THIS group
        // Note: We might need to handle the case where 'groupKey' from the plugin
        // might include package name prefixes or simply match the string we set.
        // Usually, the plugin returns the key we set.
        //
        // However, 'getActiveNotifications' might NOT return the notification we *just* showed immediately.
        // It's safer to *assume* the current one + any others we find, OR
        // just append the current one to the list of "others" found.
        //
        // Let's try finding the others (excluding current `id`) and then adding current `id` info manually
        // to ensure we have the latest data for the summary.

        final otherNotifications = activeNotifications.where((n) {
          return n.groupKey == grpId && n.id != grpId.hashCode && n.id != id;
        }).toList();

        List<String> lines = otherNotifications.map((e) {
          final title = e.title.toString();

          return title;
        }).toList();
        // Add the current one (since it might not be in active list yet or we want to be sure)
        if (title != null) {
          // We should add it to the list to show in inbox style.
          // Note: order might matter. Usually latest at bottom or top.
          lines.add(title);
        }

        logger.f(lines);

        if (lines.isEmpty) return; // Should not happen since we just added one.
        List<String>? data=SharedPreferencesClass.getStringList("$grpId-text");
        InboxStyleInformation inboxStyleInformation = InboxStyleInformation(
          data!,
          contentTitle: "${lines.length} Updates",
          summaryText: "${lines.length} Updates",
        );

        final summaryDetails = NotificationDetails(
          android: AndroidNotificationDetails(
            "daily_channel_id_$grpId",
            "Daily Notifications Channel $grpId",
            channelDescription: "Daily Notification Channel $grpId",
            styleInformation: inboxStyleInformation,
            setAsGroupSummary: true,
            groupKey: grpId,
            importance: Importance.max,
            priority: Priority.max,
          ),
          iOS: const DarwinNotificationDetails(),
        );

        // Show the summary notification. The ID for the summary should be unique per group but constant for that group.
        logger.e("Id - $id");
        await _flutterLocalNotificationsPlugin.show(
          id, // Unique ID for this group's summary
          "Group Summary $grpId", // Title often ignored by Android in summary view but good for debug
          "Overlay body", // Body often ignored
          summaryDetails,
        );
      }
    }
  }

  Future<void> showNotificationChannel_1({int id = 0, String? title, String? body}) async {
    logger.f("Notification Channel 1 Called");
    return _flutterLocalNotificationsPlugin.show(id, title, body, notificationDetailsChannel_1());
  }

  static Future<void> clearNotificationById(int notifId) async {
    await _flutterLocalNotificationsPlugin.cancel(notifId);
  }

  static clearNotifications() {
    try {
      _flutterLocalNotificationsPlugin.cancelAll();
    } catch (e) {
      logger.e('clearNotifications :: $e');
    }
  }
}
