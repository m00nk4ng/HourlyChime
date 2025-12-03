import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hourlychime_flutter/core/services/notification_service.dart';
import 'package:hourlychime_flutter/data/repositories/user_preference_repository.dart';
import 'package:hourlychime_flutter/data/data_sources/user_preference_datasource.dart';
import 'package:hourlychime_flutter/ui/chime_list_page.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

Future<void> _configureLocalTimeZone() async {
  if (kIsWeb || Platform.isLinux) {
    return;
  }
  tz.initializeTimeZones();
  if (Platform.isWindows) {
    return;
  }
  final TimezoneInfo timeZone = await FlutterTimezone.getLocalTimezone();
  tz.setLocalLocation(tz.getLocation(timeZone.identifier));
}

Future<NotificationService> _initNotificationsService() async {
  // For Flutter Local Notifications
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationService notificationService = NotificationService(
    flutterLocalNotificationsPlugin,
  );

  // For Android
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('app_icon');

  // For iOS (can be used for MacOS as well)
  final DarwinInitializationSettings
  initializationSettingsDarwin = DarwinInitializationSettings(
    // ?: We disable the requests here and ask for it later in the app by first diableing the permission
    // requestSoundPermission: false,
    // requestBadgePermission: false,
    // requestAlertPermission: false,
  );

  final InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsDarwin,
  );

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // ?: If you want to request for persmission later on in the app, you can run the following code
  /*
  final bool result = await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >()
      ?.requestPermissions(alert: true, badge: true, sound: true);
  */

  return notificationService;
}

UserPreferenceRepository _initUserPreference() {
  final userPreferenceDataSource = UserPreferenceDataSource();
  final userPreferenceRepository = UserPreferenceRepository(
    local: userPreferenceDataSource,
  );

  return userPreferenceRepository;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Require initialization for Services and Repositories
  await _configureLocalTimeZone();
  final notificationService = await _initNotificationsService();
  final userPreferenceRepository = _initUserPreference();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
    MainApp(
      userPreferenceRepository: userPreferenceRepository,
      notificationService: notificationService,
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    required this.userPreferenceRepository,
    required this.notificationService,
  });

  final UserPreferenceRepository userPreferenceRepository;
  final NotificationService notificationService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: ChimeListPage(
          isChimeOn: false,
          userPreferenceRepository: userPreferenceRepository,
          notificationService: notificationService,
        ),
      ),
    );
  }
}
