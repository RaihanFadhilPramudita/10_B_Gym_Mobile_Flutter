class Pelanggan {
  final int id;
  final String namaPelanggan;
  final String email;
  final String password;
  final String noTelepon;
  final String alamat;
  final String gender;
  final DateTime dateOfBirth;

  Pelanggan({
    required this.id,
    required this.namaPelanggan,
    required this.email,
    required this.password,
    required this.noTelepon,
    required this.alamat,
    required this.gender,
    required this.dateOfBirth,
  });

  factory Pelanggan.fromJson(Map<String, dynamic> json) {
    return Pelanggan(
      id: json['id'],
      namaPelanggan: json['nama_pelanggan'],
      email: json['email'],
      password: json['password'],
      noTelepon: json['no_telepon'],
      alamat: json['alamat'],
      gender: json['gender'],
      dateOfBirth: DateTime.parse(json['date_of_birth']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_pelanggan': namaPelanggan,
      'email': email,
      'password': password,
      'no_telepon': noTelepon,
      'alamat': alamat,
      'gender': gender,
      'date_of_birth': '${dateOfBirth.day}/${dateOfBirth.month}/${dateOfBirth.year}',
    };
  }
}