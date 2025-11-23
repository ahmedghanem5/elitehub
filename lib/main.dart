import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:carhup/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Firebase (لسه محتاجينه لـ Firestore و Messaging)
  await Firebase.initializeApp();

  // تهيئة Supabase
  await Supabase.initialize(
    url: 'https://ncykzmikijkdbbvnlsdu.supabase.co',
    anonKey: 'sb_publishable_VYZ04OchtedygE_yQ5fnAA_X5B7dwLI',
  );

  runApp(const CarHubApp());
}
