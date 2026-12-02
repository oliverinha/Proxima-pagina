/// Modelo que representa a ficha detalhada de uma obra na API Open Library.
class LivroDetalhe {
  /// Título da obra.
  final String titulo;

  /// Sinopse ou descrição da obra (pode ser nula se a API não informar).
  final String? descricao;

  /// Assuntos/gêneros da obra (limitados aos 8 primeiros).
  final List<String> assuntos;

  /// Data ou ano da primeira publicação em formato texto.
  final String? primeiraPublicacao;

  const LivroDetalhe({
    required this.titulo,
    this.descricao,
    required this.assuntos,
    this.primeiraPublicacao,
  });

  /// Converte o JSON da ficha da obra (`/works/{id}.json`) em [LivroDetalhe].
  ///
  /// Trata `description` tanto quando vem como [String] quanto quando vem
  /// como objeto `{"type": "...", "value": "texto"}`.
  factory LivroDetalhe.fromJson(Map<String, dynamic> json) {
    final rawDesc = json['description'];
    String? descricaoTratada;

    if (rawDesc is String) {
      descricaoTratada = rawDesc.trim();
    } else if (rawDesc is Map<String, dynamic>) {
      final valor = rawDesc['value'];
      if (valor is String) {
        descricaoTratada = valor.trim();
      }
    }

    if (descricaoTratada != null && descricaoTratada.isEmpty) {
      descricaoTratada = null;
    }

    final assuntosLista = (json['subjects'] as List?)
            ?.map((item) => item.toString())
            .take(8)
            .toList() ??
        [];

    return LivroDetalhe(
      titulo: (json['title'] ?? 'Sem título') as String,
      descricao: descricaoTratada,
      assuntos: assuntosLista,
      primeiraPublicacao: json['first_publish_date']?.toString(),
    );
  }
}
