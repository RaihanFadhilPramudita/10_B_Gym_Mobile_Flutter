class KelasOlahraga {
  final int? idKelas;
  final int idPelanggan;
  final int idTrainer; 
  final String namaKelas;
  final DateTime jadwalKelas;
  
  KelasOlahraga({
    this.idKelas,
    required this.idPelanggan,
    required this.idTrainer,
    required this.namaKelas,
    required this.jadwalKelas,
  });

  factory KelasOlahraga.fromJson(Map<String, dynamic> json) {
    return KelasOlahraga(
      idKelas: json['id_kelas'],
      idPelanggan: json['id_pelanggan'],
      idTrainer: json['id_trainer'],
      namaKelas: json['nama_kelas'],
      jadwalKelas: DateTime.parse(json['jadwal_kelas']) ,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_kelas': idKelas,
      'id_pelanggan': idPelanggan, 
      'id_trainer': idTrainer,
      'nama_kelas': namaKelas,
      'jadwal_kelas': jadwalKelas.toIso8601String(),
    };
  }
}
