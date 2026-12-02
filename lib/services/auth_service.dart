import 'package:firebase_auth/firebase_auth.dart';

/// Serviço responsável por autenticação (cadastro, login, logout e erros)
/// utilizando Firebase Authentication com e-mail e senha.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream que notifica mudanças no estado de autenticação do usuário.
  Stream<User?> observarEstado() => _auth.authStateChanges();

  /// Usuário atualmente autenticado, se houver.
  User? get usuarioAtual => _auth.currentUser;

  /// Realiza o login com e-mail e senha.
  Future<UserCredential> entrar({
    required String email,
    required String senha,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );
  }

  /// Cria uma nova conta com e-mail, senha e nome opcional (salvo em displayName).
  Future<UserCredential> cadastrar({
    String? nome,
    required String email,
    required String senha,
  }) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: senha,
    );

    final nomeLimpo = nome?.trim();
    if (nomeLimpo != null && nomeLimpo.isNotEmpty) {
      await credencial.user?.updateDisplayName(nomeLimpo);
    }

    return credencial;
  }

  /// Encerra a sessão do usuário atual.
  Future<void> sair() => _auth.signOut();

  /// Traduz os códigos de erro do [FirebaseAuthException] para mensagens em português.
  static String traduzirErro(FirebaseAuthException erro) {
    switch (erro.code) {
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'Senha fraca: use ao menos 6 caracteres.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde e tente de novo.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Não foi possível concluir. Tente novamente.';
    }
  }
}
