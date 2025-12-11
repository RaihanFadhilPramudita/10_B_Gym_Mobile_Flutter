// import 'package:flutter/material.dart';
// import 'package:b_10_gym/View/KelasPage.dart';

// class ReviewKelasPage extends StatefulWidget {
//   final Kelas kelas;
//   final bool hasMembership;

//   const ReviewKelasPage({
//     Key? key,
//     required this.kelas,
//     required this.hasMembership,
//   }) : super(key: key);

//   @override
//   _ReviewKelasPageState createState() => _ReviewKelasPageState();
// }

// class _ReviewKelasPageState extends State<ReviewKelasPage> {
//   double _rating = 0;
//   final TextEditingController _commentController = TextEditingController();
//   bool _isSubmitting = false;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Review ${widget.kelas.nama}"),
//         backgroundColor: const Color(0xFF2D1518),
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Color(0xFF2D1518), Color(0xFF3D2C31)],
//           ),
//         ),
//         child: widget.hasMembership
//           ? Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Berikan Rating dan Komentar Anda',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
                  
//                   // Rating Stars
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: List.generate(5, (index) {
//                       return GestureDetector(
//                         onTap: () => setState(() => _rating = index + 1),
//                         child: Icon(
//                           index < _rating ? Icons.star : Icons.star_border,
//                           color: index < _rating ? Colors.amber : Colors.white70,
//                           size: 40,
//                         ),
//                       );
//                     }),
//                   ),
//                   const SizedBox(height: 20),

//                   // Comment TextField
//                   TextField(
//                     controller: _commentController,
//                     maxLines: 5,
//                     style: const TextStyle(color: Colors.white),
//                     decoration: InputDecoration(
//                       hintText: 'Bagikan pengalaman Anda mengikuti kelas ini...',
//                       hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
//                       filled: true,
//                       fillColor: Colors.white.withOpacity(0.1),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide.none,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 24),

//                   // Submit Button
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: _isSubmitting ? null : _submitReview,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFFE86333),
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: _isSubmitting
//                         ? const CircularProgressIndicator(
//                             color: Colors.white,
//                             strokeWidth: 2,
//                           )
//                         : const Text(
//                             'Kirim Review',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                             ),
//                           ),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(24),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(
//                       Icons.lock_outline,
//                       color: Colors.white70,
//                       size: 64,
//                     ),
//                     const SizedBox(height: 16),
//                     const Text(
//                       'Anda harus memiliki membership untuk memberikan review.',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 24),
//                     ElevatedButton(
//                       onPressed: () => Navigator.pop(context),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFFE86333),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       child: const Text('Kembali'),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//       ),
//     );
//   }

//   Future<void> _submitReview() async {
//     if (_rating == 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Tolong pilih rating terlebih dahulu.')),
//       );
//       return;
//     }
//     if (_commentController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Tolong tulis komentar Anda.')),
//       );
//       return;
//     }

//     setState(() => _isSubmitting = true);

//     // Simulasi pengiriman data ke server
//     await Future.delayed(const Duration(seconds: 2));

//     setState(() => _isSubmitting = false);

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Review berhasil dikirim!'),
//         backgroundColor: Color(0xFFE86333),
//       ),
//     );

//     Navigator.pop(context);
//   }

//   @override
//   void dispose() {
//     _commentController.dispose();
//     super.dispose();
//   }
// }

