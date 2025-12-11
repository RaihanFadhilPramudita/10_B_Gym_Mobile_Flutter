import 'package:b_10_gym/View/introductionView.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:b_10_gym/data/ProfileImageProvider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ProfileImageProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gym PowerNest',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const IntroductionView(), // Replace with your initial user data
    );
  }
}

// class MainApp extends StatelessWidget {
//   const MainApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//       ),
//       home: const IntroductionView(),
//     );

//   }
// }