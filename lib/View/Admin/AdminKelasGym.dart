import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'AddKelasAdmin.dart';
import 'package:b_10_gym/View/Admin/TrainerListAdmin.dart';
import 'package:b_10_gym/widgets/AdminBottomNav.dart';  // Also add this for bottom nav

class KelasPage extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const KelasPage({Key? key, this.userData}) : super(key: key);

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
          return {
            'id_kelas': kelas['id_kelas'],
            'nama_kelas': kelas['nama_kelas'],
            'id_trainer': kelas['id_trainer'],
            'id_pelanggan': kelas['id_pelanggan'],
            'jadwal_kelas': kelas['jadwal_kelas'],
            'trainer': kelas['trainer'] != null ? kelas['trainer']['nama_trainer'] : 'N/A',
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

  Future<void> deleteKelas(int kelasId) async {
    try {
      final response = await http.delete(
        Uri.parse('$apiBaseUrl/kelas/$kelasId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          daftarKelas.removeWhere((kelas) => kelas['id_kelas'] == kelasId);
        });
      } else {
        throw Exception('Failed to delete kelas');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    }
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
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : error != null
                  ? Center(child: Text(error!))
                  : Column(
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
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                                    onPressed: () {
                                      if (Navigator.canPop(context)) {
                                        Navigator.pop(context);
                                      } else {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => AdminTrainerListView(
                                              userData: widget.userData ?? {
                                                'username': 'Admin',
                                                'email': 'admin@gmail.com',
                                                'role': 'admin'
                                              },
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  const Text(  // Add this Text widget
                                    'Daftar Kelas',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, color: Colors.white),
                                    onPressed: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => AddKelasPage(
                                            onClassAdded: () {
                                              fetchKelas();
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                decoration: InputDecoration(
                                  hintText: 'Cari kelas...',
                                  hintStyle:
                                      TextStyle(color: Colors.white.withOpacity(0.5)),
                                  prefixIcon: Icon(Icons.search,
                                      color: Colors.white.withOpacity(0.5)),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.1),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: daftarKelas.length,
                            itemBuilder: (context, index) {
                              final kelas = daftarKelas[index];
                              return Card(
                                color: Colors.white.withOpacity(0.1),
                                margin: const EdgeInsets.only(bottom: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child:ListTile(
                                  title: Text(
                                    kelas['nama_kelas'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Trainer ID: ${kelas['id_trainer']}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),
                                      Text(
                                        'Jadwal: ${kelas['jadwal_kelas']}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),
                                      Text(
                                        'Pelanggan ID: ${kelas['id_pelanggan']}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, color: Colors.blue),
                                        onPressed: () {
                                          // Navigate to edit kelas page
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () {
                                          deleteKelas(kelas['id_kelas']);
                                        },
                                      ),
                                    ],
                                  ),
                                )
                              );
                            },
                          ),
                        ),
                      ],
                    ),
        ),
      ),
      bottomNavigationBar: const AdminBottomNav(currentIndex: 2),
    );
  }
}