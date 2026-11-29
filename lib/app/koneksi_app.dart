import 'package:flutter/material.dart';
import 'package:fp_tekber_kel5/app/app_router.dart';
import 'package:fp_tekber_kel5/core/theme/app_theme.dart';

class KoneksiApp extends StatelessWidget {
  const KoneksiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KonekSI Alumni',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRouter.initialRoute,
      routes: AppRouter.routes,
    );
  }
}
