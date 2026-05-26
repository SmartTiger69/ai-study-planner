import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Study Planner',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const StudyPlannerScreen(),
    );
  }
}

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() =>
      _StudyPlannerScreenState();
}

class _StudyPlannerScreenState
    extends State<StudyPlannerScreen> {

  final TextEditingController subjectController =
      TextEditingController();

  final TextEditingController difficultyController =
      TextEditingController();

  final TextEditingController confidenceController =
      TextEditingController();

  final TextEditingController daysController =
      TextEditingController();

  final TextEditingController studyHoursController =
      TextEditingController();

  final TextEditingController startHourController =
      TextEditingController();

  List subjects = [];

  List timetable = [];

  List studyPlan = [];

  String recommendation = "";

  Future<void> generatePlan() async {

    final response = await http.post(
      Uri.parse('http://localhost:5000/generate-plan'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({

        "study_hours_per_day":
            int.parse(studyHoursController.text),

        "start_hour":
            int.parse(startHourController.text),

        "subjects": subjects

      }),
    );

    final data = jsonDecode(response.body);

    setState(() {

      timetable = data['timetable'];

      studyPlan = data['study_plan'];

      recommendation =
          data['recommendation'];

    });
  }

  void addSubject() {

    setState(() {

      subjects.add({

        "name": subjectController.text,

        "difficulty":
            int.parse(difficultyController.text),

        "confidence":
            int.parse(confidenceController.text),

        "days_remaining":
            int.parse(daysController.text),

      });

    });

    subjectController.clear();
    difficultyController.clear();
    confidenceController.clear();
    daysController.clear();
  }

  Color getPriorityColor(String priority) {

    if (priority == "High") {
      return Colors.red;
    }

    if (priority == "Medium") {
      return Colors.orange;
    }

    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'AI Study Planner',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            const Text(
              "Study Preferences",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: studyHoursController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                labelText: "Study Hours Per Day",
              ),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),

            TextField(
              controller: startHourController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                labelText:
                    "Preferred Start Hour (0-23)",
              ),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 30),

            const Text(
              "Add Subject",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: subjectController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                labelText: "Subject Name",
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: difficultyController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                labelText: "Difficulty (1-10)",
              ),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),

            TextField(
              controller: confidenceController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                labelText: "Confidence (1-10)",
              ),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 16),

            TextField(
              controller: daysController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                labelText: "Days Remaining",
              ),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(

                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),

                onPressed: addSubject,

                child: const Text(
                  "Add Subject",
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Subjects",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            ListView.builder(

              shrinkWrap: true,

              physics:
                  const NeverScrollableScrollPhysics(),

              itemCount: subjects.length,

              itemBuilder: (context, index) {

                final subject = subjects[index];

                return Card(

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),

                  child: ListTile(

                    title: Text(
                      subject['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      "Difficulty: ${subject['difficulty']} | "
                      "Confidence: ${subject['confidence']} | "
                      "Days Left: ${subject['days_remaining']}"
                    ),

                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(

                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.deepPurple,
                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 18,
                  ),
                ),

                onPressed: generatePlan,

                child: const Text(
                  "Generate AI Plan",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 30),

            if (recommendation.isNotEmpty)

              Container(

                width: double.infinity,

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius:
                      BorderRadius.circular(16),
                ),

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    const Text(
                      "AI Recommendation",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      recommendation,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                    ),

                  ],
                ),
              ),

            const SizedBox(height: 30),

            const Text(
              "Study Analytics",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 300,

              child: PieChart(

                PieChartData(

                  sections: studyPlan.map((item) {

                    double value =
                        item['allocated_hours'].toDouble();

                    Color color;

                    if (item['priority_label'] == "High") {
                      color = Colors.red;
                    }

                    else if (
                        item['priority_label'] == "Medium") {
                      color = Colors.orange;
                    }

                    else {
                      color = Colors.green;
                    }

                    return PieChartSectionData(

                      value: value,

                      title:
                          "${item['subject']}\n${value.toString()}h",

                      color: color,

                      radius: 100,

                      titleStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );

                  }).toList(),

                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Generated Timetable",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            ListView.builder(

              shrinkWrap: true,

              physics:
                  const NeverScrollableScrollPhysics(),

              itemCount: timetable.length,

              itemBuilder: (context, index) {

                final item = timetable[index];

                return Card(

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),

                  child: ListTile(

                    leading: CircleAvatar(

                      backgroundColor:
                          item['type'] == "Break"
                              ? Colors.grey
                              : getPriorityColor(
                                  item['priority'],
                                ),

                      child: Text(
                        item['type'] == "Break"
                            ? "B"
                            : item['priority'][0],
                      ),
                    ),

                    title: Text(
                      item['subject'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      "${item['start']} - ${item['end']}"
                    ),

                    trailing: Text(
                      item['type'],
                    ),

                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}