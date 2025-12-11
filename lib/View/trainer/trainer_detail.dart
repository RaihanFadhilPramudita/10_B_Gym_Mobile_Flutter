import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:b_10_gym/widgets/bottom_nav.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

class TrainerDetailView extends StatefulWidget {
  final Map<String, dynamic> trainer;
  final Map<String, dynamic> userData;

  const TrainerDetailView({
    super.key, 
    required this.trainer,
    required this.userData,
  });

  @override
  State<TrainerDetailView> createState() => _TrainerDetailViewState();
}

class _TrainerDetailViewState extends State<TrainerDetailView> {
  bool isLoading = true;
  Map<String, dynamic>? trainerDetails;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchTrainerDetails();
  }

  Future<void> fetchTrainerDetails() async {
    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/trainer/${widget.trainer['id']}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            trainerDetails = {
              ...widget.trainer,
              ...data['data'],
            };
            isLoading = false;
          });
        } else {
          setState(() {
            trainerDetails = widget.trainer;
            isLoading = false;
          });
        }
      } else {
        setState(() {
          trainerDetails = widget.trainer;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        trainerDetails = widget.trainer;
        isLoading = false;
      });
    }
  }

  int getRatingValue() {
    var rating = trainerDetails?['rating'] ?? widget.trainer['rating'];
    if (rating is String) {
      return double.tryParse(rating)?.round() ?? 0;
    } else if (rating is num) {
      return rating.round();
    }
    return 0;
  }

  Widget _buildTrainerImage() {
    final imageUrl = trainerDetails?['image'] ?? widget.trainer['image'];
    final bool isAssetImage = imageUrl.startsWith('assets/');

    return Hero(
      tag: 'trainer-image-${widget.trainer['id']}',
      child: Container(
        height: 250,
        width: double.infinity,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: isAssetImage 
          ? Image.asset(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('Error loading trainer image: $error');
                return Image.asset(
                  'assets/default_trainer.png',
                  fit: BoxFit.cover,
                );
              },
            )
          : CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey[800]!,
                highlightColor: Colors.grey[600]!,
                child: Container(
                  color: Colors.grey[800],
                ),
              ),
              errorWidget: (context, url, error) => Image.asset(
                'assets/default_trainer.png',
                fit: BoxFit.cover,
              ),
            ),
      ),
    ).animate().fadeIn(duration: 800.ms);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2D1518),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D1518),
        leading: const BackButton(color: Colors.white),
        title: Text(
          trainerDetails?['name'] ?? widget.trainer['name'],
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading 
        ? Center(
            child: Shimmer.fromColors(
              baseColor: Colors.grey[800]!,
              highlightColor: Colors.grey[600]!,
              child: const CircularProgressIndicator(color: Color(0xFFE86333)),
            ),
          )
        : SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTrainerImage(),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              trainerDetails?['name'] ?? widget.trainer['name'],
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Row(
                            children: List.generate(
                              getRatingValue(),
                              (_) => const Icon(Icons.star, color: Color(0xFFE86333)),
                            ),
                          ),
                        ],
                      ).animate().slideX(duration: 500.ms),
                      const SizedBox(height: 20),
                      _buildInfoCard(
                        title: 'Experience',
                        content: Text(
                          trainerDetails?['experience'] ?? widget.trainer['experience'],
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ).animate().fadeIn(delay: 200.ms).slideX(),
                      const SizedBox(height: 20),
                      _buildInfoCard(
                        title: 'Specialization',
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSpecialization('Strength Training'),
                            _buildSpecialization('Weight Loss'),
                            _buildSpecialization('Muscle Building'),
                            _buildSpecialization('Functional Fitness'),
                          ],
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideX(),
                      const SizedBox(height: 20),
                      _buildInfoCard(
                        title: 'Available Time Slots',
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTimeSlot('Morning', '06:00 - 10:00'),
                            _buildTimeSlot('Afternoon', '14:00 - 17:00'),
                            _buildTimeSlot('Evening', '18:00 - 21:00'),
                          ],
                        ),
                      ).animate().fadeIn(delay: 600.ms).slideX(),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE86333),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            showBookingDialog(context);
                          },
                          child: Text(
                            'Book Training Session',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ).animate().fadeIn(delay: 800.ms).scale(),
                    ],
                  ),
                ),
              ],
            ),
          ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 1,
        userData: widget.userData,
      ),
    );
  }

  Widget _buildInfoCard({required String title, required Widget content}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildSpecialization(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: Color(0xFFE86333),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX();
  }

  Widget _buildTimeSlot(String period, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.access_time,
            color: Color(0xFFE86333),
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            '$period: $time',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX();
  }

  void showBookingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D1518),
        title: Text(
          'Book Training Session',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        content: Text(
          'Would you like to schedule a training session with this trainer?',
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE86333),
              elevation: 8,
            ),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Training session booked successfully!',
                    style: GoogleFonts.poppins(),
                  ),
                  backgroundColor: const Color(0xFFE86333),
                ),
              );
            },
            child: Text(
              'Book Now',
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }
}