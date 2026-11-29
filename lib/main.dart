import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'landing_page.dart';
import 'models/alumni_account_summary.dart';
import 'models/alumni_personal_info.dart';
import 'screens/alumni_account_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://fswqzlaoelbaotxvkddz.supabase.co',
    publishableKey: 'sb_publishable_VCq5oKwVdHEqZbw9c5Gxaw_RJc7wotH',
  );

  runApp(const KoneksiAlumniApp());
}

class KoneksiAlumniApp extends StatelessWidget {
  const KoneksiAlumniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KonekSI Alumni',
      theme: AppTheme.light,
      home: const LandingPage(),
      routes: {
        // Rute sementara untuk membuka screen Akun Alumni.
        // Nanti diganti data dari Supabase setelah login.
        '/akun-alumni': (context) => const AlumniAccountScreen(
          account: AlumniAccountSummary.sample,
          personalInfo: AlumniPersonalInfo.sample,
        ),
      },
    );
  }
}
