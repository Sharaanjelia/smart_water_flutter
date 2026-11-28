import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase jika platform services tersedia
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('[Firebase] Berjalan dalam mode fallback/lokal: $e');
  }

  runApp(const SmartWaterApp());
}
