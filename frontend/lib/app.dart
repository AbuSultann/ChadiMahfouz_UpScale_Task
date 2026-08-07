import 'package:flutter/material.dart';

import 'screens/leads_screen.dart';
import 'theme/app_theme.dart';

class UpscaleLeadsApp extends StatelessWidget {
  const UpscaleLeadsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Upscale Leads',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LeadsScreen(),
    );
  }
}
