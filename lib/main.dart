import 'package:flutter/material.dart';
import 'screens/estimates_screen.dart';

void main() {
  runApp(const CameraEstimatorApp());
}

class CameraEstimatorApp extends StatelessWidget {
  const CameraEstimatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Camera Estimator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xff0b2d5c),
        useMaterial3: true,
      ),
      home: const EstimatesScreen(),
    );
  }
}