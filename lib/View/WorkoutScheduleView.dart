import 'package:flutter/material.dart';

class WorkoutScheduleView extends StatelessWidget {
  final List<String> workoutClasses;

  const WorkoutScheduleView({super.key, required this.workoutClasses});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Workout Schedule"),
        backgroundColor: const Color(0xFF4A90E2),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.greenAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: workoutClasses.length,
          itemBuilder: (context, index) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text(
                  workoutClasses[index],
                  style: const TextStyle(fontSize: 20),
                ),
                subtitle: const Text("Class starts at 10:00 AM"),
                trailing: ElevatedButton(
                  onPressed: () {
                    // Logic to register for the class
                  },
                  child: const Text("Join"),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
