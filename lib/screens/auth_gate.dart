import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// Porta de entrada do app: decide entre [LoginScreen] e [HomeScreen]
/// escutando `FirebaseAuth.instance.authStateChanges()`.
class AuthGate extends StatelessWidget {
  final ValueNotifier<int> abaAtual;

  const AuthGate({
    super.key,
    required this.abaAtual,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().observarEstado(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return HomeScreen(abaAtual: abaAtual);
        }

        return const LoginScreen();
      },
    );
  }
}
