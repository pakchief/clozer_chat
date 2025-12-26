import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screens/alias_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Attempting to initialize Firebase. 
    // If you haven't added google-services.json (Android) or GoogleService-Info.plist (iOS),
    // this will fail and stop the app from loading.
    await Firebase.initializeApp();
    
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
    // We continue so the UI at least shows, but Firebase features won't work.
  }

  runApp(const ClozerApp());
}

class ClozerApp extends StatelessWidget {
  const ClozerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clozer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF38BDF8),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        useMaterial3: true,
      ),
      home: const AliasScreen(),
    );
  }
}
