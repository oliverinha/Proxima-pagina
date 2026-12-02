import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo que representa um livro salvo na estante do usuário no Cloud Firestore.
class LivroEstante {
  /// ID do documento no Firestore (chave da obra sem barras, ex.: "OL27448W").
  final String id;

  /// UID do usuário dono do registro.
  final String uid;

  /// Referência original da API Open Library (ex.: "/works/OL27448W").
  final String referenciaApi;

  /// Título do livro.
  final String titulo;

  /// Autoria formatada em texto.
  final String autoria;

  /// ID da capa na Open Library (pode ser nulo).
  final int? capaId;

  /// Justificativa do usuário ("Por que merece entrar na roda de leitura?").
  final String nota;

  /// Status de leitura: `'para_ler'` ou `'lido'`.
  final String status;

  /// Data de criação do documento.
  final DateTime? criadoEm;

  /// Data da última atualização do documento.
  final DateTime? atualizadoEm;

  const LivroEstante({
    required this.id,
    required this.uid,
    required this.referenciaApi,
    required this.titulo,
    required this.autoria,
    this.capaId,
    required this.nota,
    required this.status,
    this.criadoEm,
    this.atualizadoEm,
  });

  /// Converte um [DocumentSnapshot] do Firestore em [LivroEstante].
  factory LivroEstante.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final dados = doc.data() ?? {};
    return LivroEstante(
      id: doc.id,
      uid: (dados['uid'] ?? '') as String,
      referenciaApi: (dados['referenciaApi'] ?? '') as String,
      titulo: (dados['titulo'] ?? 'Sem título') as String,
      autoria: (dados['autoria'] ?? 'Autoria não informada') as String,
      capaId: dados['capaId'] as int?,
      nota: (dados['nota'] ?? '') as String,
      status: (dados['status'] ?? 'para_ler') as String,
      criadoEm: (dados['criadoEm'] as Timestamp?)?.toDate(),
      atualizadoEm: (dados['atualizadoEm'] as Timestamp?)?.toDate(),
    );
  }

  /// Indica se o livro já foi marcado como lido.
  bool get foiLido => status == 'lido';

  /// Texto amigável para exibição do status na interface.
  String get statusLabel => foiLido ? 'Lido' : 'Para ler';
}
