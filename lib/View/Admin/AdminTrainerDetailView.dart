import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:b_10_gym/widgets/AdminBottomNav.dart';
import 'package:b_10_gym/View/Admin/TrainerListAdmin.dart';

class AdminTrainerDetailView extends StatefulWidget {
  final Map<String, dynamic>? trainer;
  final Map<String, dynamic> userData;
  final Function? onUpdate;

  const AdminTrainerDetailView({
    Key? key, 
    this.trainer,
    required this.userData,
    this.onUpdate,
  }) : super(key: key);

  @override
  State<AdminTrainerDetailView> createState() => _AdminTrainerDetailViewState();
}

class _AdminTrainerDetailViewState extends State<AdminTrainerDetailView> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  String? error;
  File? _imageFile;
  
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final experienceController = TextEditingController();
  final ratingController = TextEditingController();
  final descriptionController = TextEditingController();
  
  // For Android emulator use 10.0.2.2, for real device use your actual IP
  final String apiBaseUrl = 'http://10.0.2.2:8000/api';

  @override
  void initState() {
    super.initState();
    _loadTrainerData();
  }

  void _loadTrainerData() {
    if (widget.trainer != null) {
      nameController.text = widget.trainer!['nama_trainer'] ?? '';
      emailController.text = widget.trainer!['email'] ?? '';
      phoneController.text = widget.trainer!['phone'] ?? '';
      experienceController.text = widget.trainer!['pengalaman'] ?? '';
      ratingController.text = widget.trainer!['rating']?.toString() ?? '0.0';
      descriptionController.text = widget.trainer!['description'] ?? '';
    }
  }

  Future<void> _pickImage() async {
    if (isLoading) return;

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() => _imageFile = File(image.path));
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image: $e');
    }
  }

  Future<void> _saveTrainer() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() {
    isLoading = true;
    error = null;
  });

  try {
    final url = widget.trainer == null
        ? '$apiBaseUrl/trainer'
        : '$apiBaseUrl/trainer/${widget.trainer!['id_trainer']}';

    // Create map of fields
    final Map<String, String> fields = {
      'nama_trainer': nameController.text,
      'email': emailController.text,
      'phone': phoneController.text,
      'pengalaman': experienceController.text,
      'rating': ratingController.text,
      'description': descriptionController.text,
    };

    http.Response response;

    if (_imageFile != null) {
      // If there's a new image, use MultipartRequest
      final request = http.MultipartRequest(
        widget.trainer == null ? 'POST' : 'PUT',
        Uri.parse(url),
      );

      // Add fields to request
      request.fields.addAll(fields);

      // Add image file
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        _imageFile!.path,
      ));

      // Send request and get response
      final streamedResponse = await request.send();
      response = await http.Response.fromStream(streamedResponse);
    } else {
      // If no new image, use regular request
      response = widget.trainer == null
          ? await http.post(
              Uri.parse(url),
              headers: {'Content-Type': 'application/json'},
              body: json.encode(fields),
            )
          : await http.put(
              Uri.parse(url),
              headers: {'Content-Type': 'application/json'},
              body: json.encode(fields),
            );
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (!mounted) return;
      
      widget.onUpdate?.call();
      
      _showSuccessSnackBar(widget.trainer == null 
          ? 'Trainer added successfully'
          : 'Trainer updated successfully'
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AdminTrainerListView(userData: widget.userData),
        ),
      );
    } else {
      throw Exception(json.decode(response.body)['message'] ?? 'Failed to save trainer');
    }
  } catch (e) {
    setState(() => error = e.toString());
    _showErrorSnackBar('Error: $error');
  } finally {
    setState(() => isLoading = false);
  }
}
  Future<void> _deleteTrainer() async {
    if (widget.trainer == null || isLoading) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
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
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await http.delete(
        Uri.parse('$apiBaseUrl/trainer/${widget.trainer!['id_trainer']}'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        widget.onUpdate?.call();
        
        _showSuccessSnackBar('Trainer deleted successfully');

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AdminTrainerListView(userData: widget.userData), // Changed this line
          ),
        );
    } else {
        throw Exception('Failed to delete trainer');
      }
    } catch (e) {
      setState(() => error = e.toString());
      _showErrorSnackBar('Error: $error');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE86333),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2D1518),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D1518),
        leading: const BackButton(color: Colors.white),
        title: Text(
          widget.trainer == null ? 'Add Trainer' : 'Edit Trainer',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        actions: [
          if (widget.trainer != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: isLoading ? null : _deleteTrainer,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImagePicker(),
              const SizedBox(height: 24),
              _buildFormFields(),
              if (error != null) _buildErrorMessage(),
              const SizedBox(height: 24),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AdminBottomNav(currentIndex: 0),
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: GestureDetector(
        onTap: isLoading ? null : _pickImage,
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Colors.grey[800],
            shape: BoxShape.circle,
            image: _buildProfileImage(),
          ),
          child: _buildProfileImagePlaceholder(),
        ),
      ),
    );
  }

  DecorationImage? _buildProfileImage() {
    if (_imageFile != null) {
      return DecorationImage(
        image: FileImage(_imageFile!),
        fit: BoxFit.cover,
      );
    } else if (widget.trainer?['image_url'] != null) {
      return DecorationImage(
        image: NetworkImage(widget.trainer!['image_url']),
        fit: BoxFit.cover,
      );
    }
    return null;
  }

  Widget? _buildProfileImagePlaceholder() {
    if (_imageFile == null && widget.trainer?['image_url'] == null) {
      return const Icon(Icons.add_a_photo, color: Colors.white, size: 40);
    }
    return null;
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        _buildTextField(
          controller: nameController,
          label: 'Name',
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter trainer name';
            }
            return null;
          },
        ),
        _buildTextField(
          controller: emailController,
          label: 'Email',
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter email';
            }
            if (!value.contains('@')) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        _buildTextField(
          controller: phoneController,
          label: 'Phone',
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter phone number';
            }
            return null;
          },
        ),
        _buildTextField(
          controller: experienceController,
          label: 'Experience',
          maxLines: 2,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter experience';
            }
            return null;
          },
        ),
        _buildTextField(
          controller: ratingController,
          label: 'Rating (0-5)',
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter rating';
            }
            final rating = double.tryParse(value);
            if (rating == null || rating < 0 || rating > 5) {
              return 'Rating must be between 0 and 5';
            }
            return null;
          },
        ),
        _buildTextField(
          controller: descriptionController,
          label: 'Description',
          maxLines: 3,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter description';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: !isLoading,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: isLoading ? Colors.grey : Colors.white70,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFE86333)),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.red),
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        error!,
        style: const TextStyle(color: Colors.red),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE86333),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: isLoading ? null : _saveTrainer,
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                widget.trainer == null ? 'Add Trainer' : 'Save Changes',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    experienceController.dispose();
    ratingController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}