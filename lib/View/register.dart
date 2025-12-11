import 'package:flutter/material.dart';
import 'package:b_10_gym/entity/Pelanggan.dart';
import 'package:b_10_gym/requests/PelangganRequests.dart';
import 'package:b_10_gym/View/login.dart';
import 'package:fluttertoast/fluttertoast.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  TextEditingController usernameController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController reenterPasswordController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  String? selectedGender;

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Konfirmasi Pendaftaran'),
            content: const Text('Apakah anda yakin akan mendaftar?'),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Ya'),
              ),
            ],
          );
        },
      );

      if (confirm != true) return;

      setState(() => _isLoading = true);

      try {
        final dateParts = dateController.text.split('/');
        final formattedDate =
            '${dateParts[2]}-${dateParts[1].padLeft(2, '0')}-${dateParts[0].padLeft(2, '0')}';

        final pelanggan = Pelanggan(
          id: 0,
          namaPelanggan: usernameController.text,
          email: emailController.text,
          password: passwordController.text,
          noTelepon: phoneController.text,
          alamat: addressController.text,
          gender: selectedGender!,
          dateOfBirth: DateTime.parse(formattedDate),
        );

        final success = await PelangganClient.register(pelanggan);

        setState(() => _isLoading = false);

        if (!mounted) return;

        if (success) {
          // Tampilkan SnackBar berhasil di atas
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Registrasi berhasil!'),
              backgroundColor: Colors.green,
              behavior:
                  SnackBarBehavior.floating, // Membuat SnackBar mengambang
              margin: const EdgeInsets.only(
                  top: 50, left: 16, right: 16), // Posisi atas
              duration: const Duration(seconds: 2),
            ),
          );

          // Navigasi ke halaman login setelah jeda
          Future.delayed(const Duration(seconds: 2), () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginView(),
              ),
              (route) => false,
            );
          });
        } else {
          // Tampilkan SnackBar gagal di atas
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Pendaftaran gagal! Terjadi kesalahan.'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.only(top: 50, left: 16, right: 16),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);

        if (!mounted) return;

        // Tampilkan SnackBar error di atas
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(top: 50, left: 16, right: 16),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D1518),
        leading: const BackButton(color: Colors.white),
        title: const Text(
          'Register',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildFormField('Username', usernameController, required: true),
                buildFormField('Phone number', phoneController, required: true),
                buildFormField('Email', emailController, required: true),
                const SizedBox(height: 16),
                const Text(
                  'Gender',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                Row(
                  children: [
                    Radio<String>(
                      value: 'Male',
                      groupValue: selectedGender,
                      onChanged: (value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                      activeColor: const Color(0xFFE86333),
                    ),
                    const Text('Male'),
                    const SizedBox(width: 20),
                    Radio<String>(
                      value: 'Female',
                      groupValue: selectedGender,
                      onChanged: (value) {
                        setState(() {
                          selectedGender = value;
                        });
                      },
                      activeColor: const Color(0xFFE86333),
                    ),
                    const Text('Female'),
                  ],
                ),
                buildDateField('Date of birth', dateController),
                buildFormField('Password', passwordController,
                    isPassword: true, required: true),
                buildFormField('Re-enter Password', reenterPasswordController,
                    isPassword: true, required: true),
                buildFormField('Address', addressController, required: true),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE86333),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _isLoading ? null : _handleRegister,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Register',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildFormField(
    String label,
    TextEditingController controller, {
    bool isPassword = false,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            if (required)
              const Text(
                ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                ),
              ),
          ],
        ),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          decoration: const InputDecoration(
            border: UnderlineInputBorder(),
          ),
          validator: (value) {
            if (required && (value == null || value.isEmpty)) {
              return '$label is required';
            }
            if (isPassword && value != null && value.length < 8) {
              return 'Password must be at least 8 characters';
            }
             if (isPassword && value != null && !value.contains('!')) {
              return 'Password harus ada tanda "!"';
            }
            if (label == 'Re-enter Password' &&
                value != passwordController.text) {
              return 'Passwords do not match';
            }
            if (label == 'Email' && !value!.contains('@')) {
              return 'Please enter a valid email address';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget buildDateField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        TextFormField(
          controller: controller,
          readOnly: true,
          decoration: const InputDecoration(
            border: UnderlineInputBorder(),
            suffixIcon: Icon(Icons.calendar_today, color: Colors.blue),
            hintText: 'Choose date of birth',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Date of birth is required';
            }
            return null;
          },
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (picked != null) {
              controller.text = '${picked.day}/${picked.month}/${picked.year}';
            }
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    reenterPasswordController.dispose();
    addressController.dispose();
    dateController.dispose();
    super.dispose();
  }
}