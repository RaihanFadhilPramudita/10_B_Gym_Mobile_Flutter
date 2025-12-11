import 'dart:io';
import 'package:flutter/material.dart';
import 'package:b_10_gym/widgets/bottom_nav.dart';
import 'package:b_10_gym/View/trainer/trainer_list.dart';
import 'package:b_10_gym/View/AlatGym.dart';
import 'package:b_10_gym/View/KelasPage.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeView extends StatefulWidget {
  final Map<String, dynamic> userData;

  const HomeView({super.key, required this.userData});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _calculateAge(String? birthDate) {
    if (birthDate == null || birthDate.isEmpty) {
      return 0; // Default jika tanggal lahir tidak tersedia
    }
    try {
      final birthday = DateTime.parse(birthDate);
      final today = DateTime.now();
      int age = today.year - birthday.year;
      if (today.month < birthday.month ||
          (today.month == birthday.month && today.day < birthday.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return 0; // Jika parsing tanggal gagal
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    final String username =
        widget.userData['nama_pelanggan'] ?? 'Madison Smith';
    final String email = widget.userData['email'] ?? 'Daniel@gmail.com';
    final String? birthDate = widget.userData['date_of_birth'];
    final int age = _calculateAge(birthDate); // Hitung umur dinamis

    return Scaffold(
      body: Container(
        color: const Color(0xFF2D1518),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(username, email),
                  const SizedBox(height: 20),
                  _buildMembershipCard(age), // Berikan `age` yang dihitung
                  const SizedBox(height: 20),
                  _buildQuickActions(),
                  const SizedBox(height: 25),
                  _buildForYouSection(),
                  const SizedBox(height: 20),
                  _buildTodayPlanSection(),
                ],
              ).animate().fadeIn(duration: 800.ms),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 0,
        userData: widget.userData,
      ),
    );
  }

Widget _buildHeader(String username, String email) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24, width: 2),
          ),
          child: Hero(
            tag: 'profile-image',
            child: CircleAvatar(
              radius: 30,
              backgroundImage: widget.userData.containsKey('profileImage')
                  ? FileImage(File(widget.userData['profileImage']))
                  : const AssetImage('assets/profile.jpg') as ImageProvider,
            ),
          ),
        ).animate()
          .fadeIn(duration: 600.ms)
          .slideX(begin: -0.2, duration: 500.ms),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello,',
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ).animate()
                .fadeIn(duration: 600.ms)
                .slideY(begin: -0.2, duration: 500.ms),
              Text(
                username,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ).animate()
                .fadeIn(delay: 200.ms, duration: 600.ms)
                .slideY(begin: -0.2, duration: 500.ms),
              Text(
                email,
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ).animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .slideY(begin: -0.2, duration: 500.ms),
            ],
          ),
        ),
        Image.asset(
          'assets/logo.png',
          width: 80,
          color: const Color(0xFFE86333),
        ).animate()
          .fadeIn(duration: 800.ms)
          .scale(delay: 200.ms),
      ],
    );
  }


  Widget _buildMembershipCard(int age) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.white70,
        highlightColor: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '28 Days Left',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Text(
              '$age Years Old',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    ).animate()
      .fadeIn(duration: 800.ms)
      .slideY(begin: 0.2, duration: 500.ms);
  }


  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    TrainerListView(userData: widget.userData),
              ),
            );
          },
          child: _buildQuickActionButton(Icons.person_2_outlined, 'Coach'),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AlatGym(), // Navigasi ke halaman AlatGym
              ),
            );
          },
          child: _buildQuickActionButton(Icons.fitness_center, 'Workout'),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => KelasPage(
                  userData: widget.userData,
                ), // Navigasi ke halaman KelasPage
              ),
            );
          },
          child: _buildQuickActionButton(Icons.timer_outlined, 'Schedule'),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(IconData icon, String label) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ).animate(onPlay: (controller) => controller.repeat())
      .shimmer(duration: 2000.ms, delay: 1000.ms);
  }

  Widget _buildForYouSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'For You',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 150,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildPromotionCard(
                'HARD\nWORK\nPAYS OFF',
                'assets/workout1.jpg',
                Colors.orange,
              ),
              const SizedBox(width: 15),
              _buildPromotionCard(
                'LET\'S DO\nIT',
                'assets/workout2.jpg',
                Colors.blue,
              ),
            ],
          ),
        ),
      ],
    );
  }

   Widget _buildPromotionCard(String text, String imagePath, Color color) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.3),
            BlendMode.darken,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: color,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    ).animate()
      .fadeIn(duration: 800.ms)
      .slideX(begin: 0.2, duration: 500.ms);
  }


  Widget _buildTodayPlanSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF3D2C31),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today Plan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          _buildWorkoutItem(
            'Push Up',
            '100 Push up a day',
            0.45,
            'Intermediate',
            'assets/pushup.jpg',
          ),
          const SizedBox(height: 15),
          _buildWorkoutItem(
            'Sit Up',
            '20 Sit up a day',
            0.75,
            'Beginner',
            'assets/situp.jpg',
          ),
          const SizedBox(height: 15),
          _buildWorkoutItem(
            'Knee Push Up',
            '20 Sit up a day',
            0.45,
            'Beginner',
            'assets/kneepushup.jpg',
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutItem(
    String title,
    String subtitle,
    double progress,
    String level,
    String imagePath,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: DecorationImage(
                image: AssetImage(imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[600],
                  color: const Color(0xFFE86333),
                  minHeight: 5,
                ),
                const SizedBox(height: 5),
                Text(
                  level,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 800.ms)
      .slideX(begin: -0.2, duration: 500.ms);
  }
  
  }