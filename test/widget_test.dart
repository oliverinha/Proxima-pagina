import 'package:flutter_test/flutter_test.dart';
import 'package:proximapagina/models/livro_busca.dart';
import 'package:proximapagina/models/livro_detalhe.dart';

void main() {
  group('LivroBusca.fromJson', () {
    test('converte JSON completo e gera autoria e livroId corretamente', () {
      final livro = LivroBusca.fromJson({
        'key': '/works/OL27448W',
        'title': 'The Lord of the Rings',
        'author_name': ['J.R.R. Tolkien'],
        'first_publish_year': 1954,
        'cover_i': 9255566,
      });

      expect(livro.chave, '/works/OL27448W');
      expect(livro.titulo, 'The Lord of the Rings');
      expect(livro.autoria, 'J.R.R. Tolkien');
      expect(livro.anoPublicacao, 1954);
      expect(livro.capaId, 9255566);
      expect(livro.livroId, 'OL27448W');
    });

    test('trata autores vazios com mensagem padrão', () {
      final livro = LivroBusca.fromJson({
        'key': '/works/OL1W',
        'title': 'Livro Sem Autor',
      });

      expect(livro.autores, isEmpty);
      expect(livro.autoria, 'Autoria não informada');
    });
  });

  group('LivroDetalhe.fromJson', () {
    test('trata description como String e limita subjects a 8 itens', () {
      final detalhe = LivroDetalhe.fromJson({
        'title': 'Dom Casmurro',
        'description': 'Um clássico da literatura brasileira.',
        'subjects': List.generate(12, (i) => 'Assunto $i'),
        'first_publish_date': '1899',
      });

      expect(detalhe.descricao, 'Um clássico da literatura brasileira.');
      expect(detalhe.assuntos.length, 8);
      expect(detalhe.primeiraPublicacao, '1899');
    });

    test('trata description como objeto {"type": ..., "value": ...}', () {
      final detalhe = LivroDetalhe.fromJson({
        'title': 'O Senhor dos Anéis',
        'description': {
          'type': '/type/text',
          'value': 'Uma jornada épica pela Terra Média.',
        },
      });

      expect(detalhe.descricao, 'Uma jornada épica pela Terra Média.');
    });
  });
}
