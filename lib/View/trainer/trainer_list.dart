import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
  List<Map<String, dynamic>> trainers = [];
  bool isLoading = true;
  String? error;
  
  final String apiBaseUrl = 'http://10.0.2.2:8000/api';

  @override
  void initState() {
    super.initState();
    fetchTrainers();
  }

  Future<void> fetchTrainers() async {
    try {
      final response = await http.get(
        Uri.parse('$apiBaseUrl/trainer'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // Add authorization token if required
          // 'Authorization': 'Bearer ${widget.userData['token']}'
        },
      ).timeout(const Duration(seconds: 10)); // Add timeout

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            trainers = List<Map<String, dynamic>>.from(data['data'].map((trainer) {
              // Map the database fields to the UI fields
              return {
                'id': trainer['id_trainer'],
                'name': trainer['nama_trainer'],
                'rating': double.tryParse(trainer['rating']?.toString() ?? '0') ?? 0.0,
                'experience': trainer['pengalaman'],
                // Use a placeholder image if image_url is null
                'image': trainer['image_url'] != null && trainer['image_url'].isNotEmpty
                    ? '$apiBaseUrl/storage/${trainer['image_url']}'
                    : 'assets/default_trainer.png',
              };
            }));
            isLoading = false;
          });
        } else {
          throw Exception(data['message'] ?? 'Failed to load trainers');
        }
      } else {
        throw Exception('Server returned status code ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
      debugPrint('Error fetching trainers: $e');
    }
  }

   @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFF2D1518),
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                backgroundColor: const Color(0xFF2D1518),
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HomeView(userData: widget.userData),
                      ),
                      (route) => false,
                    );
                  },
                ),
                title: Text(
                  'Personal Trainer',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                centerTitle: true,
              ),
              Expanded(
                child: isLoading 
                  ? _buildLoadingShimmer()
                  : error != null
                    ? _buildErrorView()
                    : RefreshIndicator(
                        onRefresh: fetchTrainers,
                        child: trainers.isEmpty
                          ? _buildEmptyView()
                          : _buildTrainersList(),
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 1,
        userData: widget.userData,
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[800]!,
          highlightColor: Colors.grey[700]!,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );
      },
    );
  }

 Widget _buildTrainersList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trainers.length,
      itemBuilder: (context, index) {
        final trainer = trainers[index];
        return _buildTrainerCard(trainer)  // Panggil buildTrainerCard di sini
        .animate()
        .fadeIn(delay: Duration(milliseconds: 100 * index))
        .slideX(
          begin: 0.3,
          end: 0,
          delay: Duration(milliseconds: 100 * index),
          curve: Curves.easeOutQuad,
        );
      },
    );
}

  Widget _buildTrainerCard(Map<String, dynamic> trainer) {
    return InkWell(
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
            CachedNetworkImage(
                imageUrl: trainer['image'],
                imageBuilder: (context, imageProvider) => CircleAvatar(
                  radius: 35,
                  backgroundImage: imageProvider,
                ),
                placeholder: (context, url) => CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.grey[800], // tambahkan background color
                  child: Shimmer.fromColors(
                    baseColor: Colors.grey[800]!,
                    highlightColor: Colors.grey[700]!,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.grey[800],
                  child: ClipOval(
                    child: Image.asset(
                      'assets/default_trainer.png',
                      fit: BoxFit.cover,
                      width: 70, // 2 * radius
                      height: 70, // 2 * radius
                    ),
                  ),
                ),
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trainer['name'],
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: List.generate(
                      trainer['rating'].round(),
                      (_) => const Icon(
                        Icons.star,
                        color: Color(0xFFE86333),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Experience: ${trainer['experience']}',
                    style: GoogleFonts.poppins(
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
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Error loading trainers',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                isLoading = true;
                error = null;
              });
              fetchTrainers();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    ).animate()
    .fadeIn()
    .scale();
  }

  Widget _buildEmptyView() {
    return Center(
      child: Text(
        'No trainers available',
        style: GoogleFonts.poppins(color: Colors.white),
      ),
    ).animate()
    .fadeIn()
    .scale();
  }
}