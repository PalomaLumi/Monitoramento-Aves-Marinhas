import 'package:flutter/material.dart';
import 'views/welcome_screen.dart';
import 'theme/app_theme.dart';
class CensoAvesApp extends StatelessWidget {
  const CensoAvesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Censo de Aves Marinhas',
      theme: AppTheme.light,
      home: const WelcomeScreen(),
    );
  }
}
