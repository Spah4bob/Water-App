import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'screens/info_screen.dart';
import 'screens/flower_screen.dart';
import 'screens/stats_screen.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  tz.initializeTimeZones();

  tz.setLocalLocation(
    tz.getLocation('Europe/Amsterdam'),
  );

  const AndroidInitializationSettings
  androidSettings =
  AndroidInitializationSettings(
      '@mipmap/ic_launcher');

  const InitializationSettings
  initializationSettings =
  InitializationSettings(
      android: androidSettings);

  await notificationsPlugin.initialize(
      initializationSettings);

  await notificationsPlugin
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(
    const AndroidNotificationChannel(
      'water_channel',
      'Water Reminder',
      description: 'Напоминания о воде',
      importance: Importance.max,
    ),
  );

  await notificationsPlugin
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();


  runApp(const MyApp());
}

final FlutterLocalNotificationsPlugin
notificationsPlugin =
FlutterLocalNotificationsPlugin();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scrollBehavior: MyScrollBehavior(),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() {
    return _MainScreenState();
  }
}

class _MainScreenState extends State<MainScreen> {

  int selectedIndex = 1;

  final List<Widget> screens = [
    const InfoScreen(),
    const FlowerScreen(),
    const StatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),

      bottomNavigationBar: BottomNavigationBar(

        currentIndex: selectedIndex,

        onTap: (index) {

          setState(() {
            selectedIndex = index;
          });

        },

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.info),
            label: "Справка",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.local_florist),
            label: "Цветок",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Статистика",
          ),

        ],
      ),
    );
  }
}

class MyScrollBehavior extends MaterialScrollBehavior {

  @override
  Widget buildOverscrollIndicator(
      BuildContext context,
      Widget child,
      ScrollableDetails details,
      ) {

    return child;
  }
}
