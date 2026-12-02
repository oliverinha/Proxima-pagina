import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth_gate.dart';
import 'services/push_service.dart';

/// Controla qual aba da HomeScreen está selecionada (0 = Buscar, 1 = Minha Estante).
final ValueNotifier<int> abaAtualGlobal = ValueNotifier<int>(0);

/// Chave global para exibir SnackBars a partir do serviço de notificações Push.
final GlobalKey<ScaffoldMessengerState> messengerKeyGlobal =
    GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicializa o Firebase Cloud Messaging (permissão, token e handlers).
  try {
    await PushService.inicializar(
      abaAtual: abaAtualGlobal,
      messengerKey: messengerKeyGlobal,
    );
  } catch (e) {
    debugPrint('Aviso ao inicializar PushService: $e');
  }

  runApp(const ProximaPaginaApp());
}

/// Widget raiz do aplicativo Próxima Página.
class ProximaPaginaApp extends StatelessWidget {
  const ProximaPaginaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final esquemaCores = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6D2E2E), // Tom vinho/marrom de livraria
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Próxima Página',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKeyGlobal,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: esquemaCores,
        textTheme: ThemeData.light().textTheme.copyWith(
              bodyMedium: const TextStyle(fontSize: 14),
              bodyLarge: const TextStyle(fontSize: 16),
            ),
      ),
      home: AuthGate(abaAtual: abaAtualGlobal),
    );
  }
}
