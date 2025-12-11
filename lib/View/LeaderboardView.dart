import 'package:flutter/material.dart';

class LeaderboardView extends StatelessWidget {
  final List<Map<String, dynamic>> leaderboardData;

  const LeaderboardView({super.key, required this.leaderboardData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Leaderboard"),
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
          itemCount: leaderboardData.length,
          itemBuilder: (context, index) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.greenAccent,
                  child: Text(
                    (index + 1).toString(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  leaderboardData[index]['name'],
                  style: const TextStyle(fontSize: 18),
                ),
                subtitle: Text(
                  "Points: ${leaderboardData[index]['points']}",
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
