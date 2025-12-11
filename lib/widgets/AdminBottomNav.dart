import 'package:flutter/material.dart';
import 'package:b_10_gym/View/Admin/AdminProfileView.dart';
import 'package:b_10_gym/View/Admin/TrainerListAdmin.dart';
import 'package:b_10_gym/View/Admin/AdminAlatGym.dart';
import 'package:b_10_gym/View/Admin/AdminKelasGym.dart';

class AdminBottomNav extends StatelessWidget {
  final int currentIndex;
  
  const AdminBottomNav({
    super.key, 
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    // Define admin data once for all cases
    final adminData = {
      'username': 'Admin',
      'email': 'admin@gmail.com',
      'role': 'admin'
    };

    return BottomNavigationBar(
      currentIndex: currentIndex,
      backgroundColor: const Color(0xFF2D1518),
      selectedItemColor: const Color(0xFFE86333),
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.fitness_center),
          label: 'Trainers',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bike_scooter),
          label: 'Alat Gym',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.event),
          label: 'Kelas',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ],
      onTap: (index) {
        if (index == currentIndex) return;
        
        switch (index) {
          case 0:
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => AdminTrainerListView(
                  userData: adminData,
                ),
              ),
            );
            break;
          case 1:
                      Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => AdminAlatGym(
                  userData: adminData,
                ),
              ),
            );
            break;
          case 2:
             Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => KelasPage(),  // Add navigation to KelasPage
              ),
            );
            break;
          case 3:
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => AdminProfileView(
                  userData: adminData,
                ),
              ),
            );
            break;
        }
      },
    );
  }
}