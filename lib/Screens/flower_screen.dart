import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

class FlowerScreen extends StatefulWidget {
  const FlowerScreen({super.key});

  @override
  State<FlowerScreen> createState() {
    return _FlowerScreenState();
  }
}

class _FlowerScreenState extends State<FlowerScreen> {

  int frame = 1;

  bool normCompletedToday = false;

  double portionSize = 250;

  int wateringsPerDay = 0;

  double? weight;

  double drankToday = 0;

  double totalWaterDrunk = 0;

  int totalDays = 0;

  int successfulDays = 0;

  String lastDate = "";

  double dailyWater = 0;

  TextEditingController weightController = TextEditingController();

  DateTime? lastWateringTime;

  int waitingSeconds = 10;

  bool isAlive = true;

  Timer? uiTimer;

  Timer? animationTimer;

  Timer? midnightTimer;

  bool isLoading = true;

  void startMidnightTimer() {

    DateTime now = DateTime.now();

    DateTime nextMidnight = DateTime(
      now.year,
      now.month,
      now.day + 1,
    );

    Duration timeUntilMidnight =
    nextMidnight.difference(now);

    midnightTimer = Timer(
      timeUntilMidnight,
          () async {

        setState(() {

          drankToday = 0;

          normCompletedToday = false;

        });

        await saveData();

        startMidnightTimer();
      },
    );
  }

  Future<void> playGrowAnimation() async {

    isAlive = false;

    List<int> frames = [4, 3, 2, 1];

    for (int frameNumber in frames) {

      setState(() {
        frame = frameNumber;
      });

      await Future.delayed(
        const Duration(milliseconds: 200),
      );
    }

    isAlive = true;

    startIdleAnimation();
  }

  Future<void> playWiltAnimation() async {

    for (int i = 1; i <= 4; i++) {

      setState(() {
        frame = i;
      });

      await Future.delayed(
        const Duration(milliseconds: 150),
      );
    }
  }

  void startIdleAnimation() {

    animationTimer?.cancel();

    bool firstFrame = true;

    animationTimer = Timer.periodic(
      const Duration(milliseconds: 500),
          (timer) {

        if (!mounted || !isAlive) return;

        setState(() {

          frame = firstFrame ? 1 : 2;

          firstFrame = !firstFrame;

        });
      },
    );
  }

  @override
  void initState() {

    super.initState();

    loadData();

    checkNewDay();

    startMidnightTimer();

    uiTimer = Timer.periodic(

      const Duration(seconds: 1),

          (timer) {

        if (mounted) {

          setState(() {

          });

        }

      },

    );

  }

  Future<void> saveData() async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setBool(
      "normCompletedToday",
      normCompletedToday,
    );

    await prefs.setDouble(
      "weight",
      weight ?? 0,
    );

    await prefs.setDouble(
      "drankToday",
      drankToday,
    );

    await prefs.setDouble(
      "totalWaterDrunk",
      totalWaterDrunk,
    );

    await prefs.setInt(
      "totalDays",
      totalDays,
    );

    await prefs.setInt(
      "successfulDays",
      successfulDays,
    );

    await prefs.setString(
      "lastDate",
      lastDate,
    );

    if (lastWateringTime != null) {

      await prefs.setString(
        "lastWateringTime",
        lastWateringTime!.toIso8601String(),
      );

    }

  }

  Future<void> resetWeight() async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.clear();

    setState(() {

      weight = null;

      dailyWater = 0;

      drankToday = 0;

      lastWateringTime = null;

    });

  }

  Future<void> loadData() async {

    final prefs =
    await SharedPreferences.getInstance();

    double? savedWeight =
    prefs.getDouble("weight");

    bool savedNormCompleted =
        prefs.getBool("normCompletedToday") ?? false;

    double savedDrankToday =
        prefs.getDouble("drankToday") ?? 0;

    double savedTotalWaterDrunk =
        prefs.getDouble("totalWaterDrunk") ?? 0;

    int savedTotalDays =
        prefs.getInt("totalDays") ?? 0;

    int savedSuccessfulDays =
        prefs.getInt("successfulDays") ?? 0;

    String savedLastDate =
        prefs.getString("lastDate") ?? "";

    String? savedLastWateringTime =
    prefs.getString("lastWateringTime");

    setState(() {

      normCompletedToday = savedNormCompleted;

      totalWaterDrunk = savedTotalWaterDrunk;

      totalDays = savedTotalDays;

      successfulDays = savedSuccessfulDays;

      lastDate = savedLastDate;

      weight = savedWeight;

      drankToday = savedDrankToday;

      if (savedLastWateringTime != null) {

        lastWateringTime =
            DateTime.parse(
              savedLastWateringTime,
            );

      }

      if (weight != null) {

        dailyWater = weight! * 35;

        wateringsPerDay =
            (dailyWater / portionSize).ceil();

        waitingSeconds =
            ((16 / wateringsPerDay) * 60).round();

      }

      isLoading = false;

      if (isAlive) {
        startIdleAnimation();
      }

    });

  }

  Future<void> checkNewDay() async {

    final prefs =
    await SharedPreferences.getInstance();

    String today =
    DateTime.now().toString().split(' ')[0];

    if (lastDate != today) {

      drankToday = 0;

      normCompletedToday = false;

      await prefs.setString(
        "lastDate",
        today,
      );

      await saveData();

      setState(() {});
    }
  }

  Future<void> waterFlower() async {

    if (!canWaterFlower()) {
      return;
    }

    setState(() {

      isAlive = true;

      frame = 1;

      lastWateringTime = DateTime.now();

      drankToday += 250;

      if (drankToday >= dailyWater) {
        normCompletedToday = true;
      }

      totalWaterDrunk += 250;

    });

    await playGrowAnimation();

    await NotificationService.cancelAll();

    await NotificationService.scheduleNotification(waitingSeconds);

    Timer(
      Duration(seconds: waitingSeconds),
          () async {

        if (!mounted) return;

        animationTimer?.cancel();

        isAlive = false;
        frame = 1;

        await playWiltAnimation();
      },
    );

    saveData();

  }

  @override
  void dispose() {

    uiTimer?.cancel();

    animationTimer?.cancel();

    midnightTimer?.cancel();

    weightController.dispose();

    super.dispose();

  }

  bool canWaterFlower() {

    if (lastWateringTime == null) {
      return true;
    }

    Duration difference =
    DateTime.now().difference(lastWateringTime!);

    return difference.inSeconds >= waitingSeconds;
  }

  void saveWeight() {

    setState(() {

      weight = double.tryParse(
        weightController.text,
      );

      if (weight != null) {

        dailyWater = weight! * 35;

        wateringsPerDay =
            (dailyWater / portionSize).ceil();

        waitingSeconds =
            ((16 / wateringsPerDay) * 60).round();

      }

    });

    saveData();

  }

  @override
  Widget build(BuildContext context) {

    int remainingSeconds = 0;

    if (lastWateringTime != null) {

      Duration difference =
      DateTime.now().difference(lastWateringTime!);

      remainingSeconds = waitingSeconds - difference.inSeconds;

      if (remainingSeconds < 0) {
        remainingSeconds = 0;
      }

    }

    int hours = remainingSeconds ~/ 3600;

    int minutes = (remainingSeconds % 3600) ~/ 60;

    int seconds = remainingSeconds % 60;

    String remainingTime = "";

    if (hours > 0) {
      remainingTime += "$hours ч ";
    }

    if (minutes > 0) {
      remainingTime += "$minutes мин ";
    }

    if (seconds > 0 || remainingSeconds == 0) {
      remainingTime += "$seconds сек";
    }

    if (isLoading) {

      return const Scaffold(

        body: Center(
          child: CircularProgressIndicator(),
        ),

      );

    }

    if (weight == null) {

      return Scaffold(

        appBar: AppBar(
          title: const Text("Ваш вес"),
        ),

        body: Center(

          child: Padding(

            padding: const EdgeInsets.all(20),

            child: Column(

              mainAxisAlignment:
              MainAxisAlignment.center,

              children: [

                const Text(
                  "Введите ваш вес",
                  style: TextStyle(
                    fontSize: 24,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: weightController,

                  keyboardType:
                  TextInputType.number,

                  decoration:
                  const InputDecoration(
                    border:
                    OutlineInputBorder(),
                    hintText: "Вес в кг",
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: saveWeight,
                  child:
                  const Text("Сохранить"),
                ),

              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.blue,

        title: const Text(
          "Цветок",
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [

          IconButton(

            icon: const Icon(
              Icons.restart_alt,
              size: 45,
            ),

            onPressed: resetWeight,

          ),

        ],
      ),

      body: Center(

        child: Padding(

          padding: const EdgeInsets.all(20),

          child: SingleChildScrollView(
            child: Column(

              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                Text(
                  "Ваша норма:",
                  style: TextStyle(
                    fontSize: 18,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  "${dailyWater.toStringAsFixed(0)} мл",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Image.asset(
                  isAlive
                      ? "assets/idle$frame.png"
                      : "assets/lose$frame.png",
                  height: 300,
                ),

                const SizedBox(height: 30),

                Text(
                  isAlive ? "Цветок здоров" : "Цветок завял",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                if (canWaterFlower() && !normCompletedToday)

                  ElevatedButton(

                    onPressed: waterFlower,

                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        "Полить",
                        style: TextStyle(
                          fontSize: 22,
                        ),
                      ),
                    ),

                  )

                else

                  Column(

                    children: [

                      Text(
                        "Последний полив: ${lastWateringTime == null
                            ? "Еще не поливали"
                            : TimeOfDay.fromDateTime(
                          lastWateringTime!,
                        ).format(context)}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        "Осталось: $remainingTime",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                    ],
                  ),

                const SizedBox(height: 10),

                Container(
                  height: 35,

                  child: Stack(

                    alignment: Alignment.center,

                    children: [

                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 500),

                        tween: Tween<double>(
                          begin: 0,
                          end: dailyWater > 0
                              ? drankToday / dailyWater
                              : 0,
                        ),

                        builder: (context, value, child) {

                          return LinearProgressIndicator(
                            value: value,
                            minHeight: 35,
                            borderRadius: BorderRadius.circular(20),
                          );

                        },
                      ),

                      Text(
                        "${drankToday.toStringAsFixed(0)} / ${dailyWater.toStringAsFixed(0)} мл",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                    ],
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}