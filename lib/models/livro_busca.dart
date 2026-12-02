/// Modelo que representa um livro retornado na busca da API Open Library.
class LivroBusca {
  /// Referência única da obra na Open Library (ex.: "/works/OL27448W").
  final String chave;

  /// Título do livro.
  final String titulo;

  /// Lista de autores (pode vir vazia da API).
  final List<String> autores;

  /// Ano da primeira publicação (pode ser nulo).
  final int? anoPublicacao;

  /// ID da capa na Open Library (pode ser nulo).
  final int? capaId;

  const LivroBusca({
    required this.chave,
    required this.titulo,
    required this.autores,
    this.anoPublicacao,
    this.capaId,
  });

  /// Converte o mapa JSON retornado pela Open Library em um objeto [LivroBusca].
  factory LivroBusca.fromJson(Map<String, dynamic> json) => LivroBusca(
        chave: (json['key'] ?? '') as String,
        titulo: (json['title'] ?? 'Sem título') as String,
        autores: (json['author_name'] as List?)
                ?.map((autor) => autor.toString())
                .toList() ??
            [],
        anoPublicacao: json['first_publish_year'] as int?,
        capaId: json['cover_i'] as int?,
      );

  /// Retorna os autores separados por vírgula ou um texto padrão se vazio.
  String get autoria =>
      autores.isEmpty ? 'Autoria não informada' : autores.join(', ');

  /// Extrai o identificador da obra sem barras para usar como ID no Firestore
  /// (ex.: "/works/OL27448W" -> "OL27448W").
  String get livroId =>
      chave.split('/').where((parte) => parte.isNotEmpty).last;
}
