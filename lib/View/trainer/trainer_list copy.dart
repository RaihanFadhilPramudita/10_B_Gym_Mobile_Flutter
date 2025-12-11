import 'package:flutter/material.dart';
import 'package:b_10_gym/widgets/bottom_nav.dart';
import 'package:b_10_gym/View/trainer/trainer_detail.dart';
import 'package:b_10_gym/View/home.dart';

class TrainerListView extends StatefulWidget {
  final Map<String, dynamic> userData;

  const TrainerListView({
    super.key, 
    required this.userData
  });

  @override
  State<TrainerListView> createState() => _TrainerListViewState();
}

class _TrainerListViewState extends State<TrainerListView> {
  final List<Map<String, dynamic>> trainers = [
    {
      'name': 'Budi Prayoga',
      'rating': 5,
      'image': 'assets/trainer1.jpg',
      'specialities': ['Weight Training', 'HIIT', 'Functional Training'],
      'email': 'budi.prayoga@gym.com',
      'phone': '+62 812-3456-7890',
      'description': 'Certified personal trainer with 5+ years of experience in strength training and functional fitness. Specializes in helping clients achieve their fitness goals through personalized workout programs.',
      'experience': '5+ years',
      'certifications': ['ACE Certified', 'NASM-CPT']
    },
    // ... rest of the trainers data ...
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2D1518),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D1518),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            // Navigate to HomeView and remove all routes in between
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => HomeView(userData: widget.userData),
              ),
              (route) => false, // This removes all routes from the stack
            );
          },
        ),
        title: const Text(
          'Personal Trainer',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: trainers.length,
        itemBuilder: (context, index) {
          final trainer = trainers[index];
          return Card(
            color: Colors.white.withOpacity(0.1),
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TrainerDetailView(
                      trainer: trainer,
                      userData: widget.userData,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundImage: AssetImage(trainer['image']),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trainer['name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: List.generate(
                              trainer['rating'],
                              (_) => const Icon(Icons.star, 
                                color: Color(0xFFE86333), 
                                size: 20
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Experience: ${trainer['experience']}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white70,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 1,
        userData: widget.userData,
      ),
    );
  }
}