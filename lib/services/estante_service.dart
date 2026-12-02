import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/livro_busca.dart';
import '../models/livro_estante.dart';

/// Serviço responsável pelo CRUD da estante do usuário no Cloud Firestore.
///
/// Caminho dos documentos: `usuarios/{uid}/estante/{livroId}`
class EstanteService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Referência à coleção `estante` do usuário autenticado no momento.
  CollectionReference<Map<String, dynamic>> _colecaoEstante() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _firestore.collection('usuarios').doc(uid).collection('estante');
  }

  /// Salva um novo livro na estante do usuário (operação Create).
  Future<void> salvar({
    required LivroBusca livro,
    required String nota,
    required String status,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await _colecaoEstante().doc(livro.livroId).set({
      'uid': uid,
      'referenciaApi': livro.chave,
      'titulo': livro.titulo,
      'autoria': livro.autoria,
      'capaId': livro.capaId,
      'nota': nota.trim(),
      'status': status,
      'criadoEm': FieldValue.serverTimestamp(),
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }

  /// Escuta em tempo real os livros da estante, ordenados por `atualizadoEm` desc.
  Stream<List<LivroEstante>> listar() {
    return _colecaoEstante()
        .orderBy('atualizadoEm', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LivroEstante.fromFirestore(doc))
              .toList(),
        );
  }

  /// Busca um livro específico na estante pelo seu [livroId].
  Future<LivroEstante?> buscarPorId(String livroId) async {
    final doc = await _colecaoEstante().doc(livroId).get();
    if (!doc.exists) return null;
    return LivroEstante.fromFirestore(doc);
  }

  /// Atualiza a nota e o status de um livro já salvo na estante.
  Future<void> atualizar(
    String livroId, {
    required String nota,
    required String status,
  }) async {
    await _colecaoEstante().doc(livroId).update({
      'nota': nota.trim(),
      'status': status,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }

  /// Alterna rapidamente o status entre `'para_ler'` e `'lido'`.
  Future<void> alternarStatus(LivroEstante livro) async {
    final novoStatus = livro.foiLido ? 'para_ler' : 'lido';
    await _colecaoEstante().doc(livro.id).update({
      'status': novoStatus,
      'atualizadoEm': FieldValue.serverTimestamp(),
    });
  }

  /// Remove um livro da estante do usuário.
  Future<void> excluir(String livroId) async {
    await _colecaoEstante().doc(livroId).delete();
  }
}
