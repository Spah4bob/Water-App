import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {

  Timer? timer;

  double totalWaterDrunk = 0;

  int totalDays = 0;

  int successfulDays = 0;

  @override
  void initState() {
    super.initState();

    loadStats();

    timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => loadStats(),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> loadStats() async {

    final prefs =
    await SharedPreferences.getInstance();

    setState(() {

      totalWaterDrunk =
          prefs.getDouble("totalWaterDrunk") ?? 0;

      totalDays =
          prefs.getInt("totalDays") ?? 0;

      successfulDays =
          prefs.getInt("successfulDays") ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {

    double average =
    totalDays > 0
        ? totalWaterDrunk / totalDays
        : 0;

    double successPercent =
    totalDays > 0
        ? successfulDays * 100 / totalDays
        : 0;

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.blue,

        title: const Text(
          "Статистика",
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(

          children: [

            ListTile(
              leading: const Icon(Icons.water_drop),
              title: const Text("Всего выпито"),
              subtitle: Text(
                "${(totalWaterDrunk / 1000).toStringAsFixed(2)} л",
              ),
            ),

            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text("Дней использования"),
              subtitle: Text("$totalDays"),
            ),

            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text("Дней с выполненной нормой"),
              subtitle: Text("$successfulDays"),
            ),

            ListTile(
              leading: const Icon(Icons.percent),
              title: const Text("Успешность"),
              subtitle: Text(
                "${successPercent.toStringAsFixed(2)}%",
              ),
            ),

            ListTile(
              leading: const Icon(Icons.analytics),
              title: const Text("Среднее за день"),
              subtitle: Text(
                "${average.toStringAsFixed(0)} мл",
              ),
            ),

          ],
        ),
      ),
    );
  }
}