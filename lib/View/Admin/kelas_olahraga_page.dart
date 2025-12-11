// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:b_10_gym/View/models/kelas_olahraga_model.dart';
// import 'package:b_10_gym/api/kelas_olahraga_api.dart';
// import 'kelas_olahraga_form_page.dart';

// class KelasOlahragaPage extends StatefulWidget {
//   @override
//   _KelasOlahragaPageState createState() => _KelasOlahragaPageState();
// }

// class _KelasOlahragaPageState extends State<KelasOlahragaPage> {
//   List<KelasOlahraga> kelasList = [];
//   bool isLoading = true;
//   String? error;

//   @override
//   void initState() {
//     super.initState();
//     loadKelas();
//   }

//   Future<void> loadKelas() async {
//     try {
//       final kelas = await KelasOlahragaApi.getKelas();
//       setState(() {
//         kelasList = kelas;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         error = e.toString();
//         isLoading = false;
//       });
//     }
//   }

//   Future<void> deleteKelas(int id) async {
//     try {
//       await KelasOlahragaApi.deleteKelas(id);
//       await loadKelas();
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Kelas berhasil dihapus'))
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e'))
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (error != null) {
//       return Center(child: Text('Error: $error'));
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Daftar Kelas'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.add),
//             onPressed: () => Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => KelasOlahragaFormPage())
//             ).then((_) => loadKelas()),
//           ),
//         ],
//       ),
//       body: ListView.builder(
//         itemCount: kelasList.length,
//         itemBuilder: (context, index) {
//           final kelas = kelasList[index];
//           return ListTile(
//             title: Text(kelas.namaKelas),
//             subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(kelas.jadwalKelas)),
//             trailing: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.edit),
//                   onPressed: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => KelasOlahragaFormPage(kelas: kelas)
//                     )
//                   ).then((_) => loadKelas()),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.delete),
//                   onPressed: () => showDialog(
//                     context: context,
//                     builder: (_) => AlertDialog(
//                       title: const Text('Konfirmasi'),
//                       content: const Text('Yakin ingin menghapus kelas ini?'),
//                       actions: [
//                         TextButton(
//                           child: const Text('Batal'),
//                           onPressed: () => Navigator.pop(context),
//                         ),
//                         TextButton(
//                           child: const Text('Hapus'),
//                           onPressed: () {
//                             Navigator.pop(context);
//                             deleteKelas(kelas.idKelas!);
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }