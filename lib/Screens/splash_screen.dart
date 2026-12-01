import 'dart:async';

import 'package:flutter/material.dart';
import 'package:frizalia/Screens/login_screen.dart';
import 'package:frizalia/Screens/pantalla_principal.dart';
import 'package:frizalia/Services/api_service.dart';
import 'package:frizalia/Utils/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(milliseconds: 700), () async {
      final restaurada = await ApiService.instance.restaurarSesion();
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => restaurada
          ? HomeScreen(correo: '${ApiService.instance.usuario?['correo'] ?? ''}')
          : const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.rosaSuave,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo_frizalia.png', width: 180),
            const SizedBox(height: 20),
            const Text(
              'Frizalia',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.texto,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: AppColors.rosaFuerte),
          ],
        ),
      ),
    );
  }
}
