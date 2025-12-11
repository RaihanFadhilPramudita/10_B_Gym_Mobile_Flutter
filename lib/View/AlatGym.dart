import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:b_10_gym/widgets/bottom_nav.dart';
import 'package:b_10_gym/View/DetailAlatGym.dart';

class AlatGym extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AlatGym({super.key, this.userData});

  @override
  _AlatGymState createState() => _AlatGymState();
}

class _AlatGymState extends State<AlatGym> {
  List<Map<String, dynamic>> alatGym = [];
  bool isLoading = true;
  String? error;

  final String apiBaseUrl = 'http://10.0.2.2:8000/api';

  @override
  void initState() {
    super.initState();
    fetchAlatGym();
  }

  // Modified image loading code for the equipment card
Widget _buildEquipmentCard(Map<String, dynamic> alat) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.1),
      borderRadius: BorderRadius.circular(25),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              alat['name'],
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  alat['description'],
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: alat['image_url'].startsWith('assets/')
                    ? Image.asset(
                        alat['image_url'],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 100,
                            height: 100,
                            color: Colors.grey[800],
                            child: const Icon(Icons.error, color: Colors.white),
                          );
                        },
                      )
                    : CachedNetworkImage(
                        imageUrl: alat['image_url'],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey[800]!,
                          highlightColor: Colors.grey[700]!,
                          child: Container(
                            width: 100,
                            height: 100,
                            color: Colors.white,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 100,
                          height: 100,
                          color: Colors.grey[800],
                          child: const Icon(Icons.error, color: Colors.white),
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE86333),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailAlatGym(
                    alat: alat,
                    userData: widget.userData,
                  ),
                ),
              );
            },
            child: Text(
              'Detail Alat',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  )
  .animate()
  .fadeIn()
  .slideX(
    begin: 0.3,
    end: 0,
    curve: Curves.easeOutQuad,
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D1518),
        leading: const BackButton(color: Colors.white),
        title: Text(
          'Alat Gym',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2D1518), Color(0xFF3D2C31)],
          ),
        ),
        child: isLoading
            ? _buildLoadingShimmer()
            : error != null
                ? _buildErrorView()
                : RefreshIndicator(
                    onRefresh: fetchAlatGym,
                    child: alatGym.isEmpty
                        ? _buildEmptyView()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            itemCount: alatGym.length,
                            itemBuilder: (context, index) {
                              return _buildEquipmentCard(alatGym[index]);
                            },
                          ),
                  ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 1,
        userData: widget.userData ?? {},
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
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Error loading gym equipment',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                isLoading = true;
                error = null;
              });
              fetchAlatGym();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE86333),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    )
    .animate()
    .fadeIn()
    .scale();
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.fitness_center,
            color: Colors.white54,
            size: 64,
          ).animate()
          .shake(delay: const Duration(milliseconds: 500)),
          const SizedBox(height: 16),
          Text(
            'No gym equipment available',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ],
      ),
    ).animate()
    .fadeIn()
    .slideY(begin: 0.3, end: 0);
  }

  Future<void> fetchAlatGym() async {
    try {
      final response = await http.get(
        Uri.parse('$apiBaseUrl/alat_gym'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            alatGym = List<Map<String, dynamic>>.from(data['data'].map((item) {
              return {
                'id': item['id_alat'],
                'name': item['nama_alat'],
                'description': item['keterangan'],
                'image_url': item['image_url'] ?? 'assets/gym_equipment.png',
              };
            }));
            isLoading = false;
          });
        } else {
          throw Exception(data['message'] ?? 'Failed to load gym equipment');
        }
      } else {
        throw Exception('Server returned status code ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
      debugPrint('Error fetching alat gym: $e');
    }
  }
}