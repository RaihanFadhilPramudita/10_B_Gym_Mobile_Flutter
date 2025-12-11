import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:b_10_gym/widgets/Bottom_nav.dart';
import 'package:b_10_gym/View/DetailKelasView.dart';

class KelasPage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const KelasPage({super.key, required this.userData});

  @override
  _KelasPageState createState() => _KelasPageState();
}

class _KelasPageState extends State<KelasPage> {
  List<Map<String, dynamic>> daftarKelas = [];
  bool isLoading = true;
  String? error;
  
  final String apiBaseUrl = 'http://10.0.2.2:8000/api';

  @override
  void initState() {
    super.initState();
    fetchKelas();
  }

  Future<void> fetchKelas() async {
    try {
      final response = await http.get(
        Uri.parse('$apiBaseUrl/kelas'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          daftarKelas = List<Map<String, dynamic>>.from(data['data'].map((kelas) {
            final String namaKelas = kelas['nama_kelas']?.toString() ?? 'Untitled Class';
            final String jadwalKelas = kelas['jadwal_kelas']?.toString() ?? DateTime.now().toIso8601String();
            final dynamic trainerData = kelas['trainer'];
            
            return {
              'id_kelas': kelas['id_kelas'] ?? 0,
              'nama_kelas': namaKelas,
              'id_trainer': kelas['id_trainer'] ?? 0,
              'id_pelanggan': kelas['id_pelanggan'] ?? 0,
              'jadwal_kelas': jadwalKelas,
              'trainer': trainerData != null ? trainerData['nama_trainer']?.toString() ?? 'N/A' : 'N/A',
              'jenis_kelas': _getJenisKelas(namaKelas),
              'durasi': _getDurasiKelas(namaKelas),
              'waktu': _getWaktuKelas(jadwalKelas),
            };
          }));
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load kelas');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  String _getJenisKelas(String namaKelas) {
    final String nameLower = namaKelas.toLowerCase();
    if (nameLower.contains('strength')) return 'Pemula';
    if (nameLower.contains('cardio')) return 'Intermediet';
    return 'Lanjut';
  }

  String _getDurasiKelas(String namaKelas) {
    final String nameLower = namaKelas.toLowerCase();
    if (nameLower.contains('strength')) return '90';
    if (nameLower.contains('cardio')) return '60';
    return '120';
  }

  String _getWaktuKelas(String jadwal) {
    try {
      final date = DateTime.parse(jadwal);
      return '${date.hour.toString().padLeft(2, '0')}:00 - ${(date.hour + 1).toString().padLeft(2, '0')}:00 WIB';
    } catch (e) {
      return 'Waktu tidak tersedia';
    }
  }

  String formatDateTime(String dateTime) {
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

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Daftar Kelas',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : error != null
                        ? Center(
                            child: Text(
                              error!,
                              style: const TextStyle(color: Colors.white),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: daftarKelas.length,
                            itemBuilder: (context, index) {
                              final kelas = daftarKelas[index];
                              return _buildKelasCard(kelas);
                            },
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

  Widget _buildKelasCard(Map<String, dynamic> kelas) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          kelas['nama_kelas'] ?? 'Untitled Class',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundImage: const AssetImage('assets/default_trainer.png'),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            kelas['trainer'] ?? 'N/A',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/class.jpg',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Pelaksanaan:', formatDateTime(kelas['jadwal_kelas'] ?? '')),
                _buildInfoRow('Durasi:', '${kelas['durasi'] ?? '0'} Menit'),
                _buildInfoRow('Pukul:', kelas['waktu'] ?? 'Tidak tersedia'),
                _buildInfoRow('Jenis Kelas:', kelas['jenis_kelas'] ?? 'Tidak tersedia'),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE86333),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailKelasView(
                          kelas: kelas,
                          userData: widget.userData,
                        ),
                      ),
                    );
                    
                    // Refresh list jika kelas selesai
                    if (result == true) {
                      fetchKelas();
                    }
                  },
                    child: const Text(
                      'Detail Kelas',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}