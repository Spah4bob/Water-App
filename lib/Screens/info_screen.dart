import 'package:flutter/material.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.blue,

        title: const Text(
          "О воде",
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(16),

        children: [

          buildInfoCard(
            title: "От чего зависит норма воды?",
            description:
            "Количество необходимой воды зависит от веса, возраста, активности и температуры окружающей среды.",
            color: Colors.blue,
            icon: Icons.water_drop,
          ),

          buildInfoCard(
            title: "Вес тела",
            description:
            "Чем больше вес человека, тем больше воды требуется организму для нормальной работы.",
            color: Colors.green,
            icon: Icons.monitor_weight,
          ),

          buildInfoCard(
            title: "Физическая активность",
            description:
            "Во время тренировок и активного образа жизни организм теряет больше жидкости через пот.",
            color: Colors.orange,
            icon: Icons.directions_run,
          ),

          buildInfoCard(
            title: "Погода и температура",
            description:
            "В жаркую погоду организм теряет больше воды для охлаждения тела, поэтому пить нужно чаще.",
            color: Colors.red,
            icon: Icons.wb_sunny,
          ),

          buildInfoCard(
            title: "Почему важно пить воду?",
            description:
            "Вода помогает работе органов, поддерживает концентрацию и регулирует температуру тела.",
            color: Colors.cyan,
            icon: Icons.favorite,
          ),

          buildInfoCard(
            title: "Недостаток воды",
            description:
            "Недостаток жидкости может вызывать усталость, головную боль и снижение концентрации.",
            color: Colors.deepPurple,
            icon: Icons.warning,
          ),

        ],
      ),
    );
  }

  Widget buildInfoCard({
    required String title,
    required String description,
    required Color color,
    required IconData icon,
  }) {

    return Container(

      margin: const EdgeInsets.only(bottom: 20),

      padding: const EdgeInsets.all(11),

      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(25),
      ),

      child: Row(

        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Expanded(
            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),

              ],
            ),
          ),

          const SizedBox(width: 20),

          Icon(
            icon,
            size: 70,
            color: Colors.white,
          ),

        ],
      ),
    );
  }
}