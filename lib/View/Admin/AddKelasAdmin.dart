import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

class AddKelasPage extends StatefulWidget {
  final Function? onClassAdded;

  const AddKelasPage({Key? key, this.onClassAdded}) : super(key: key);

  @override
  _AddKelasPageState createState() => _AddKelasPageState();
}

class _AddKelasPageState extends State<AddKelasPage> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  String? error;

  final namaKelasController = TextEditingController();
  final jadwalKelasController = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  
  // You might want to fetch these from API
  String? selectedTrainerId;
  String? selectedPelangganId;
  
  final String apiBaseUrl = 'http://10.0.2.2:8000/api';

  Future<void> _selectDateTime() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: selectedTime ?? TimeOfDay.now(),
      );
      
      if (time != null) {
        setState(() {
          selectedDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
          jadwalKelasController.text = DateFormat('yyyy-MM-dd HH:mm:ss')
              .format(selectedDate!);
        });
      }
    }
  }

  Future<void> _saveKelas() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await http.post(
        Uri.parse('$apiBaseUrl/kelas'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'nama_kelas': namaKelasController.text,
          'id_trainer': int.parse(selectedTrainerId ?? '1'), // Default to 1 for now
          'id_pelanggan': int.parse(selectedPelangganId ?? '1'), // Default to 1 for now
          'jadwal_kelas': jadwalKelasController.text,
        }),
      );

      if (response.statusCode == 201) {
        if (!mounted) return;
        widget.onClassAdded?.call();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kelas berhasil ditambahkan'),
            backgroundColor: Color(0xFFE86333),
          ),
        );
        
        Navigator.pop(context);
      } else {
        throw Exception('Failed to add class');
      }
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => isLoading = false);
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
                    const Expanded(
                      child: Text(
                        'Tambah Kelas',
                        style: TextStyle(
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
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextField(
                          controller: namaKelasController,
                          label: 'Nama Kelas',
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'Nama kelas harus diisi';
                            }
                            return null;
                          },
                        ),
                        _buildTextField(
                          controller: jadwalKelasController,
                          label: 'Jadwal Kelas',
                          readOnly: true,
                          onTap: _selectDateTime,
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'Jadwal harus diisi';
                            }
                            return null;
                          },
                        ),
                        // You would typically fetch these from API and use DropdownButton
                        _buildTextField(
                          label: 'ID Trainer',
                          onChanged: (value) {
                            setState(() {
                              selectedTrainerId = value;
                            });
                          },
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'ID Trainer harus diisi';
                            }
                            return null;
                          },
                        ),
                        _buildTextField(
                          label: 'ID Pelanggan',
                          onChanged: (value) {
                            setState(() {
                              selectedPelangganId = value;
                            });
                          },
                          validator: (value) {
                            if (value?.isEmpty ?? true) {
                              return 'ID Pelanggan harus diisi';
                            }
                            return null;
                          },
                        ),
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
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
                            onPressed: isLoading ? null : _saveKelas,
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Simpan',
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    TextEditingController? controller,
    required String label,
    TextInputType? keyboardType,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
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
        validator: validator,
      ),
    );
  }

  @override
  void dispose() {
    namaKelasController.dispose();
    jadwalKelasController.dispose();
    super.dispose();
  }
}