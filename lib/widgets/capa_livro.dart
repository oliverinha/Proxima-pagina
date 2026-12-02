import 'package:flutter/material.dart';

/// Widget que exibe a capa do livro a partir do `capaId` da Open Library.
///
/// Quando `capaId` é nulo ou ocorre erro ao carregar a imagem,
/// exibe um ícone de livro como alternativa.
class CapaLivro extends StatelessWidget {
  final int? capaId;
  final double largura;
  final double altura;
  final bool tamanhoGrande;

  const CapaLivro({
    super.key,
    required this.capaId,
    this.largura = 52,
    this.altura = 76,
    this.tamanhoGrande = false,
  });

  @override
  Widget build(BuildContext context) {
    final corFundo = Theme.of(context).colorScheme.surfaceContainerHighest;
    final corIcone = Theme.of(context).colorScheme.primary;

    if (capaId == null) {
      return _placeholder(corFundo, corIcone);
    }

    final sufixo = tamanhoGrande ? 'L' : 'M';
    final url = 'https://covers.openlibrary.org/b/id/$capaId-$sufixo.jpg';

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: largura,
        height: altura,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(corFundo, corIcone),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: largura,
            height: altura,
            decoration: BoxDecoration(
              color: corFundo,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
      ),
    );
  }

  Widget _placeholder(Color corFundo, Color corIcone) {
    return Container(
      width: largura,
      height: altura,
      decoration: BoxDecoration(
        color: corFundo,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.menu_book_rounded,
        color: corIcone,
        size: largura * 0.5,
      ),
    );
  }
}
