import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:b_10_gym/widgets/AdminBottomNav.dart';
import 'package:b_10_gym/View/Admin/AdminTrainerDetailView.dart';

class AdminTrainerListView extends StatefulWidget {
  final Map<String, dynamic> userData;

  const AdminTrainerListView({
    Key? key, 
    required this.userData
  }) : super(key: key);

  @override
  State<AdminTrainerListView> createState() => _AdminTrainerListViewState();
}

class _AdminTrainerListViewState extends State<AdminTrainerListView> {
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
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            trainers = List<Map<String, dynamic>>.from(data['data'].map((trainer) {
              return {
                'id_trainer': trainer['id_trainer'],
                'nama_trainer': trainer['nama_trainer'],
                'email': trainer['email'],
                'phone': trainer['phone'],
                'pengalaman': trainer['pengalaman'],
                'rating': double.tryParse(trainer['rating']?.toString() ?? '0') ?? 0.0,
                'description': trainer['description'],
                'image_url': trainer['image_url'] != null && trainer['image_url'].isNotEmpty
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

  Future<void> deleteTrainer(int trainerId) async {
    try {
      final response = await http.delete(
        Uri.parse('$apiBaseUrl/trainer/$trainerId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Trainer deleted successfully'),
            backgroundColor: Color(0xFFE86333),
          ),
        );
        fetchTrainers(); // Refresh the list
      } else {
        throw Exception('Failed to delete trainer');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting trainer: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showDeleteConfirmation(int trainerId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2D1518),
          title: const Text(
            'Confirm Delete',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to delete this trainer?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                deleteTrainer(trainerId);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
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
                
                title: const Text(
                  'Manage Trainers',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminTrainerDetailView(
                            userData: widget.userData,
                            onUpdate: fetchTrainers,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                centerTitle: true,
              ),
              Expanded(
                child: isLoading 
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFE86333)))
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
      bottomNavigationBar: const AdminBottomNav(currentIndex: 0),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Error loading trainers',
            style: const TextStyle(color: Colors.white),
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
    );
  }

  Widget _buildEmptyView() {
    return const Center(
      child: Text(
        'No trainers available',
        style: TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _buildTrainersList() {
    return ListView.builder(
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
                  builder: (context) => AdminTrainerDetailView(
                    trainer: trainer,
                    userData: widget.userData,
                    onUpdate: fetchTrainers,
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
                    backgroundImage: trainer['image_url'].startsWith('assets/')
                        ? AssetImage(trainer['image_url'])
                        : NetworkImage(trainer['image_url']) as ImageProvider,
                    onBackgroundImageError: (e, s) {
                      debugPrint('Error loading trainer image: $e');
                    },
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trainer['nama_trainer'],
                          style: const TextStyle(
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
                          'Experience: ${trainer['pengalaman']}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    color: const Color(0xFF2D1518),
                    icon: const Icon(Icons.more_vert, color: Colors.white70),
                    onSelected: (value) {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AdminTrainerDetailView(
                              trainer: trainer,
                              userData: widget.userData,
                              onUpdate: fetchTrainers,
                            ),
                          ),
                        );
                      } else if (value == 'delete') {
                        _showDeleteConfirmation(trainer['id_trainer']);
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Text(
                          'Edit',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}