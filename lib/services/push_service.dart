import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

/// Handler top-level obrigatório para mensagens recebidas com o app em segundo plano.
@pragma('vm:entry-point')
Future<void> handlerSegundoPlano(RemoteMessage message) async {
  debugPrint('FCM segundo plano: ${message.messageId}');
}

/// Serviço responsável pela configuração de notificações Push via Firebase Cloud Messaging.
class PushService {
  /// Inicializa permissões, token FCM e listeners de primeiro/segundo plano.
  static Future<void> inicializar({
    required ValueNotifier<int> abaAtual,
    required GlobalKey<ScaffoldMessengerState> messengerKey,
  }) async {
    final messaging = FirebaseMessaging.instance;

    // 1. Solicita permissão de notificações (exibe diálogo no Android 13+).
    await messaging.requestPermission();

    // 2. Obtém o token do dispositivo e imprime apenas no console (não exibir na tela).
    try {
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      debugPrint('FCM TOKEN: $token');
    } catch (e) {
      debugPrint('Erro ao obter FCM token: $e');
    }

    // 3. Registra o handler de segundo plano.
    FirebaseMessaging.onBackgroundMessage(handlerSegundoPlano);

    // 4a. Toque na notificação com o app em segundo plano.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _abrirEstanteEMostrarMensagem(
        message,
        abaAtual: abaAtual,
        messengerKey: messengerKey,
      );
    });

    // 4b. Toque na notificação com o app totalmente fechado.
    final mensagemInicial = await messaging.getInitialMessage();
    if (mensagemInicial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _abrirEstanteEMostrarMensagem(
          mensagemInicial,
          abaAtual: abaAtual,
          messengerKey: messengerKey,
        );
      });
    }

    // 5. Notificação recebida com o app aberto em primeiro plano.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final titulo = message.notification?.title ?? 'Próxima Página';
      final corpo = message.notification?.body ?? '';
      final texto = corpo.isEmpty ? titulo : '$titulo: $corpo';
      _mostrarSnackBar(messengerKey, texto);
    });
  }

  /// Seleciona a aba "Minha Estante" (índice 1) e exibe o texto da notificação.
  static void _abrirEstanteEMostrarMensagem(
    RemoteMessage message, {
    required ValueNotifier<int> abaAtual,
    required GlobalKey<ScaffoldMessengerState> messengerKey,
  }) {
    abaAtual.value = 1;
    final texto = message.notification?.body ??
        message.notification?.title ??
        'Você abriu uma notificação do clube de leitura.';
    _mostrarSnackBar(messengerKey, texto);
  }

  static void _mostrarSnackBar(
    GlobalKey<ScaffoldMessengerState> messengerKey,
    String texto,
  ) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }
}
