import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:b_10_gym/widgets/bottom_nav.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:b_10_gym/View/review_detail_view.dart';

class HistoryKelasView extends StatefulWidget {
  final Map<String, dynamic> userData;

  const HistoryKelasView({
    Key? key,
    required this.userData,
  }) : super(key: key);

  @override
  State<HistoryKelasView> createState() => _HistoryKelasViewState();
}

class _HistoryKelasViewState extends State<HistoryKelasView> {
  List<Map<String, dynamic>> historyKelas = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _initializeLocale();
  }

  Future<void> _initializeLocale() async {
    await initializeDateFormatting('id_ID', null);
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    try {
      final idPelanggan = widget.userData['id_pelanggan']?.toString() ?? '';
      
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/kelas/history/$idPelanggan'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['data'] is List) {
          setState(() {
            historyKelas = (responseData['data'] as List).map((item) {
              return {
                'nama_kelas': item['nama_kelas']?.toString() ?? 'Untitled Class',
                'trainer': item['trainer']?.toString() ?? 'N/A',
                'tanggal_selesai': item['tanggal_selesai']?.toString() ?? DateTime.now().toString(),
              };
            }).toList();
            isLoading = false;
          });
        } else {
          throw Exception('Data structure is invalid');
        }
      } else {
        throw Exception('Failed to load history');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  String formatDate(String date) {
    try {
      final DateTime dateTime = DateTime.parse(date);
      return DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(dateTime);
    } catch (e) {
      return date;
    }
  }

  Color _getCardColor(String className) {
    final nameLower = className.toLowerCase();
    if (nameLower.contains('yoga')) return Colors.green;
    if (nameLower.contains('zumba')) return Colors.orange;
    if (nameLower.contains('pilates')) return Colors.blue;
    if (nameLower.contains('body')) return Colors.red;
    return const Color(0xFFE86333);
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'Riwayat Kelas',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              if (isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE86333),
                    ),
                  ),
                )
              else if (error != null)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error: $error',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE86333),
                          ),
                          onPressed: () => _initializeLocale(),
                          child: Text(
                            'Coba Lagi',
                            style: GoogleFonts.poppins(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (historyKelas.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_edu,
                          size: 64,
                          color: Colors.white.withOpacity(0.5),
                        ).animate()
                          .scale(duration: 500.ms)
                          .then()
                          .shake(),
                        const SizedBox(height: 16),
                        Text(
                          'Belum ada riwayat kelas',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ).animate()
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.3, end: 0),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _initializeLocale(),
                    color: const Color(0xFFE86333),
                    child:// ... [Previous imports and class declarations remain the same]

// Update the card layout in the ListView.builder:
ListView.builder(
  padding: const EdgeInsets.all(16),
  itemCount: historyKelas.length,
  itemBuilder: (context, index) {
    final kelas = historyKelas[index];
    final Color cardColor = _getCardColor(kelas['nama_kelas'] ?? '');
    
    return GestureDetector( // Tambahkan ini
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReviewDetailView(kelas: kelas),
          ),
        );
      },
      child: Container( // Container yang sudah ada sebelumnya
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.black.withOpacity(0.3),
          border: Border.all(
            color: cardColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cardColor.withOpacity(0.15),
                Colors.black.withOpacity(0.1),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Class name and check icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: cardColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: cardColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        kelas['nama_kelas'] ?? 'Untitled Class',
                        style: GoogleFonts.poppins(
                          color: cardColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.green.withOpacity(0.8),
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Trainer info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.black26,
                      backgroundImage: const AssetImage('assets/default_trainer.png'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kelas['trainer']?.toString().replaceAll(RegExp(r'\{|\}|id_trainer:|nama_trainer:'), '') ?? 'N/A',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 12,
                              ),
                              children: [
                                TextSpan(text: 'Pengalaman: 6 years, rating: 4.5'),
                              ],
                            ),
                          ),
                          Text(
                            'Professional Trainer',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Date completed
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Colors.white.withOpacity(0.5),
                        size: 14,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Selesai pada: ${formatDate(kelas['tanggal_selesai'])}',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate()
      .fadeIn(delay: Duration(milliseconds: 100 * index))
      .slideX(begin: 0.2, end: 0));
  },
),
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
}