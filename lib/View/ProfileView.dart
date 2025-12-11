import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:b_10_gym/widgets/bottom_nav.dart';
import 'package:b_10_gym/View/login.dart';
import 'package:b_10_gym/View/EditProfileView.dart';
import 'package:b_10_gym/View/HistoriKelas.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileView extends StatefulWidget {
  final Map<String, dynamic> userData;

  const ProfileView({super.key, required this.userData});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }
  int _calculateAge(String? birthDate) {
    if (birthDate == null || birthDate.isEmpty) {
      return 0; // Default jika tanggal lahir tidak ada
    }
    try {
      final birthday = DateTime.parse(birthDate);
      final now = DateTime.now();
      int age = now.year - birthday.year;
      if (now.month < birthday.month ||
          (now.month == birthday.month && now.day < birthday.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return 0; // Jika parsing gagal
    }
  }

  void _loadProfileImage() {
    if (widget.userData.containsKey('profileImage')) {
      final imagePath = widget.userData['profileImage'];
      if (imagePath != null && File(imagePath).existsSync()) {
        setState(() {
          _profileImage = File(imagePath);
        });
      }
    }
  }

  Future<void> _getImageFromCamera() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      await _saveProfileImage();
    }
  }

  Future<void> _getImageFromGallery() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      await _saveProfileImage();
    }
  }

  Future<void> _saveProfileImage() async {
    if (_profileImage != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = path.basename(_profileImage!.path);
      final savedImage = await _profileImage!.copy('${appDir.path}/$fileName');
      widget.userData['profileImage'] = savedImage.path;
    }
  }

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF3D2C31),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.white),
                title: const Text(
                  'Take a photo',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _getImageFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text(
                  'Choose from gallery',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _getImageFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(15),
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.white,
        ),
        onTap: onTap,
      ),
    ).animate().fade(duration: 500.ms).scale(delay: 100.ms, duration: 500.ms);
  }

  Future<void> _showLogoutConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false); // Cancel logout
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true); // Confirm logout
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (result == true) {
      // Menampilkan Toast setelah logout
      Fluttertoast.showToast(
        msg: "Berhasil Logout",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black.withOpacity(0.7),
        textColor: Colors.white,
        fontSize: 16.0,
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginView(),
        ),
        (route) => false,
      );
    }
  }

 Widget _buildMembershipCard() {
    final String? birthDate = widget.userData['date_of_birth'];
    final int age = _calculateAge(birthDate);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly',
                style: GoogleFonts.montserrat(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '28 Days Left',
                style: GoogleFonts.montserrat(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          Text(
            '$age Years Old',
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ],
      ),
    ).animate().fade(duration: 500.ms).scale(delay: 100.ms, duration: 500.ms);
  }
  Widget _buildProfileHeader() {
  return Column(
    children: [
      Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: _profileImage != null
                ? Image.file(
                    _profileImage!,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  )
                : Image.asset(
                    'assets/profile.jpg',
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                  ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _showImageSourceOptions,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE86333),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF2D1518),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      Text(
        widget.userData['nama_pelanggan'] ?? 'Madison Smith',
        style: GoogleFonts.montserrat(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ).animate().fade(duration: 500.ms).scale(delay: 100.ms, duration: 500.ms),
      Text(
        widget.userData['email'] ?? 'madisons@example.com',
        style: GoogleFonts.montserrat(
          color: Colors.white70,
          fontSize: 16,
        ),
      ).animate().fade(duration: 500.ms).scale(delay: 200.ms, duration: 500.ms),
      const SizedBox(height: 10),
      Text(
        'Birthday: ${widget.userData['date_of_birth'] ?? 'April 1st'}',
        style: GoogleFonts.montserrat(
          color: Colors.white70,
          fontSize: 16,
        ),
      ).animate().fade(duration: 500.ms).scale(delay: 300.ms, duration: 500.ms),
    ],
  );
}


   @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFF2D1518),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Text(
                  'Profile',
                  style: GoogleFonts.montserrat(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                _buildProfileHeader(),
                const SizedBox(height: 20),
                _buildMembershipCard(),
                const SizedBox(height: 30),
               Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        _buildMenuItem(Icons.person_outline, 'Profile',
                            onTap: () async {
                          final updatedData = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EditProfileView(userData: widget.userData),
                            ),
                          );
                          if (updatedData != null) {
                            setState(() {
                              widget.userData.addAll(updatedData);
                              _loadProfileImage();
                            });
                          }
                        }),
                        _buildMenuItem(
                          Icons.history_outlined, 
                          'History',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HistoryKelasView(
                                  userData: widget.userData,
                                ),
                              ),
                            );
                          }
                        ),
                        _buildMenuItem(Icons.lock_outline, 'Privacy Policy'),
                        _buildMenuItem(Icons.settings_outlined, 'Settings'),
                        _buildMenuItem(Icons.headset_mic_outlined, 'Help'),
                        _buildMenuItem(
                          Icons.logout,
                          'Logout',
                          onTap: _showLogoutConfirmation,  // Kembalikan ke fungsi logout yang benar
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 3,
        userData: widget.userData,
      ),
    );
  }
}