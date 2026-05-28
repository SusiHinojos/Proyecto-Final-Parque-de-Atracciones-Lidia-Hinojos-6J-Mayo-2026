import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Text(
                'Jardín de las\nMaravillas',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.primary,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Lidia Susana Hinojos Sierra 6J',
                style: TextStyle(color: AppTheme.textGrey, fontSize: 13),
              ),
              const SizedBox(height: 24),
              const Text(
                'Vive momentos inolvidables en un parque\nlleno de adrenalina, magia y experiencias\npara toda la familia',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textGrey, fontSize: 14),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const LoginScreen(isAdmin: true))),
                child: const Text('INICIAR SESIÓN COMO ADMINISTRADOR'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryLight),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const LoginScreen(isAdmin: false))),
                child: const Text('INICIAR SESIÓN COMO USUARIO'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const RegisterScreen())),
                child: const Text('CREAR CUENTA'),
              ),
              const SizedBox(height: 16),
              const Icon(Icons.attractions,
                  color: AppTheme.primary, size: 40),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}