import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Arquivo placeholder para compilação inicial.
///
/// IMPORTANTE: Este arquivo NÃO contém chaves reais.
/// Antes de rodar o app conectado ao Firebase, execute na raiz do projeto:
///   flutterfire configure
/// Esse comando irá sobrescrever este arquivo com as credenciais do seu projeto.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions não foi configurado para Web. '
        'Execute "flutterfire configure".',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions não suportado para esta plataforma. '
          'Execute "flutterfire configure" para Android.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCjGdUifuozyc8AoOzghhhcWZFtHyJ0QAw',
    appId: '1:1079268585891:android:63063af98d1652ea746a16',
    messagingSenderId: '1079268585891',
    projectId: 'proxima-pagina-3157e',
    storageBucket: 'proxima-pagina-3157e.firebasestorage.app',
  );
}
