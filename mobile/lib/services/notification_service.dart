import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/quote_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _pgChannel =
      AndroidNotificationChannel(
    'pg_updates',
    'New PG Updates',
    description: 'Notifications when new PG hostels are listed',
    importance: Importance.high,
  );

  static const AndroidNotificationChannel _quoteChannel =
      AndroidNotificationChannel(
    'daily_quote',
    'Daily Motivational Quote',
    description: 'Daily 8:00 AM motivational quote',
    importance: Importance.defaultImportance,
  );

  static Function(String pgId)? onPgNotificationTap;

  static Future<void> initialize({
    required Function(String pgId) onTapPg,
  }) async {
    onPgNotificationTap = onTapPg;
    if (kIsWeb) return;
    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        if (details.payload != null && details.payload!.isNotEmpty) {
          try {
            final data = jsonDecode(details.payload!) as Map<String, dynamic>;
            final pgId = data['pgId']?.toString();
            if (pgId != null && pgId.isNotEmpty) {
              onPgNotificationTap?.call(pgId);
            }
          } catch (_) {}
        }
      },
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_pgChannel);
    await androidPlugin?.createNotificationChannel(_quoteChannel);
    await androidPlugin?.requestNotificationsPermission();

    await scheduleDailyQuoteNotification();
    await _initFcm();
  }

  static Future<void> _initFcm() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      await messaging.subscribeToTopic('all_users');

      // Foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = message.notification;
        if (notification != null) {
          _localNotifications.show(
            notification.hashCode,
            notification.title ?? 'New PG Added',
            notification.body ?? '',
            NotificationDetails(
              android: AndroidNotificationDetails(
                _pgChannel.id,
                _pgChannel.name,
                channelDescription: _pgChannel.description,
                importance: Importance.high,
                priority: Priority.high,
              ),
            ),
            payload: jsonEncode(message.data),
          );
        }
      });

      // Background tap
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final pgId = message.data['pgId']?.toString();
        if (pgId != null && pgId.isNotEmpty) {
          onPgNotificationTap?.call(pgId);
        }
      });

      // Terminated state tap
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        final pgId = initialMessage.data['pgId']?.toString();
        if (pgId != null && pgId.isNotEmpty) {
          Future.delayed(const Duration(milliseconds: 600), () {
            onPgNotificationTap?.call(pgId);
          });
        }
      }
    } catch (e) {
      debugPrint('FCM setup skipped (configure google-services.json): $e');
    }
  }

  static Future<String?> getFcmToken() async {
    if (kIsWeb) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }

  static Future<void> scheduleDailyQuoteNotification() async {
    try {
      final quote = QuoteModel.getTodayQuote();
      final now = tz.TZDateTime.now(tz.local);
      var scheduled =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, 8, 0);
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      await _localNotifications.zonedSchedule(
        8001,
        'Morning Motivation',
        '"${quote.text}" — ${quote.author}',
        scheduled,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _quoteChannel.id,
            _quoteChannel.name,
            channelDescription: _quoteChannel.description,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Daily quote schedule skipped: $e');
    }
  }
}
