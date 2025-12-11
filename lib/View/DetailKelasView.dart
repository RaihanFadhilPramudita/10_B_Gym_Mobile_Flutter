import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:b_10_gym/widgets/bottom_nav.dart';
import 'package:http/http.dart' as http;

class DetailKelasView extends StatelessWidget {
  final Map<String, dynamic> kelas;
  final Map<String, dynamic> userData;

  const DetailKelasView({
    Key? key,
    required this.kelas,
    required this.userData,
  }) : super(key: key);

  final String baseUrl = 'http://10.0.2.2:8000';

  bool _hasAccess() {
    return userData['id_pelanggan'].toString() == kelas['id_pelanggan'].toString();
  }

  String _formatDateTime(String dateTime) {
    try {
      final date = DateTime.parse(dateTime);
      return '${date.day} ${_getMonthName(date.month)} ${date.year}';
    } catch (e) {
      return 'Tanggal tidak tersedia';
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[month - 1];
  }

  Future<void> _completeClass(BuildContext context) async {
    try {
      // Show confirmation dialog
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: const Color(0xFF2D1518),
            title: Text(
              'Konfirmasi Selesai',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: Text(
              'Apakah Anda yakin telah menyelesaikan kelas ini?',
              style: GoogleFonts.poppins(
                color: Colors.white70,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Batal',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE86333),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'Yakin',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      );

      if (confirm != true || !context.mounted) return;

      // Call the complete endpoint
      final response = await http.post(
        Uri.parse('$baseUrl/api/kelas/${kelas['id_kelas']}/complete'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (!context.mounted) return;

      if (response.statusCode == 200) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Kelas berhasil diselesaikan dan ditambahkan ke riwayat!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: const Color(0xFF4CAF50),
          ),
        );

        // Return to previous screen with refresh trigger
        Navigator.pop(context, true);
      } else {
        // Parse error message
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Gagal menyelesaikan kelas');
      }
    } catch (e) {
      if (!context.mounted) return;
      
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error: ${e.toString()}',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
      
      print('Error completing class: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasAccess()) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF2D1518),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Detail Kelas',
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
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 64,
                    color: Colors.white.withOpacity(0.5),
                  ).animate()
                    .scale(duration: 500.ms)
                    .then()
                    .shake(),
                  const SizedBox(height: 24),
                  Text(
                    'Maaf, Anda tidak memiliki akses untuk kelas ini',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ).animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2D1518), Color(0xFF3D2C31)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Hero(
                      tag: 'class-image-${kelas['id_kelas']}',
                      child: Image.asset(
                        'assets/class.jpg',
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.cover,
                      ),
                    ).animate()
                      .fadeIn(duration: 800.ms)
                      .scale(begin: const Offset(1.1, 1.1)),
                    Positioned(
                      top: 16,
                      left: 16,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black26,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              kelas['nama_kelas'] ?? 'Untitled Class',
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE86333).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              kelas['jenis_kelas'] ?? 'N/A',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFE86333),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ).animate()
                        .fadeIn(duration: 600.ms)
                        .slideX(begin: -0.2),

                      const SizedBox(height: 20),
                      _buildInfoSection(
                        title: 'Trainer',
                        content: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: const AssetImage('assets/default_trainer.png'),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  kelas['trainer'] ?? 'N/A',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  'Professional Trainer',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ).animate()
                        .fadeIn(delay: 200.ms)
                        .slideX(begin: 0.2),

                      const SizedBox(height: 20),
                      _buildInfoSection(
                        title: 'Jadwal',
                        content: Column(
                          children: [
                            _buildInfoRow(
                              icon: Icons.calendar_today,
                              label: 'Tanggal',
                              value: _formatDateTime(kelas['jadwal_kelas']),
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              icon: Icons.access_time,
                              label: 'Waktu',
                              value: kelas['waktu'] ?? 'Tidak tersedia',
                            ),
                            const SizedBox(height: 12),
                            _buildInfoRow(
                              icon: Icons.timer,
                              label: 'Durasi',
                              value: '${kelas['durasi']} Menit',
                            ),
                          ],
                        ),
                      ).animate()
                        .fadeIn(delay: 400.ms)
                        .slideX(begin: -0.2),

                      const SizedBox(height: 20),
                      _buildInfoSection(
                        title: 'Manfaat Kelas',
                        content: Column(
                          children: [
                            _buildBenefitItem('Meningkatkan kekuatan dan daya tahan tubuh'),
                            _buildBenefitItem('Membakar kalori dan lemak'),
                            _buildBenefitItem('Meningkatkan fleksibilitas'),
                            _buildBenefitItem('Mengurangi stress'),
                          ],
                        ),
                      ).animate()
                        .fadeIn(delay: 600.ms)
                        .slideX(begin: 0.2),

                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE86333),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => _completeClass(context),
                          child: Text(
                            'Selesaikan Kelas',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ).animate()
                        .fadeIn(delay: 800.ms)
                        .scale(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 1,
        userData: userData,
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required Widget content,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              color: const Color(0xFFE86333),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE86333).withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFFE86333)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBenefitItem(String benefit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFE86333).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.check,
              color: Color(0xFFE86333),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              benefit,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    ).animate()
      .fadeIn(delay: const Duration(milliseconds: 800))
      .slideX(begin: 0.2);
  }
}