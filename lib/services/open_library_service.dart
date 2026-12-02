import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/livro_busca.dart';
import '../models/livro_detalhe.dart';

/// Modos de busca suportados pela API Open Library.
enum ModoBusca {
  titulo('Título', 'title'),
  autor('Autor', 'author'),
  geral('Geral', 'q');

  final String rotulo;
  final String parametro;

  const ModoBusca(this.rotulo, this.parametro);
}

/// Exceção lançada quando não há conexão com a internet ou ocorre timeout.
class SemConexaoException implements Exception {
  const SemConexaoException();
}

/// Exceção lançada quando o servidor retorna status != 200 ou JSON inválido.
class RespostaInvalidaException implements Exception {
  final int? codigoHttp;

  const RespostaInvalidaException([this.codigoHttp]);
}

/// Serviço responsável pelas requisições HTTP GET à API pública Open Library.
class OpenLibraryService {
  static const _host = 'openlibrary.org';
  static const _timeout = Duration(seconds: 15);
  static const _headers = {
    'User-Agent': 'ProximaPagina/1.0 (projeto academico IFRO)',
  };

  final http.Client _client;

  OpenLibraryService({http.Client? client}) : _client = client ?? http.Client();

  /// Busca livros na Open Library pelo [termo] e [modo] escolhido.
  ///
  /// Retorna uma lista de [LivroBusca] (vazia se `numFound == 0`).
  /// Lança [SemConexaoException] ou [RespostaInvalidaException] em caso de falha.
  Future<List<LivroBusca>> buscarLivros(
    String termo, {
    ModoBusca modo = ModoBusca.geral,
  }) async {
    final uri = Uri.https(_host, '/search.json', {
      modo.parametro: termo.trim(),
      'limit': '20',
      'fields': 'key,title,author_name,first_publish_year,cover_i,edition_count',
    });

    final dados = await _executarGetJson(uri);
    final numFound = (dados['numFound'] as int?) ?? 0;
    final docs = dados['docs'] as List?;

    if (numFound == 0 || docs == null || docs.isEmpty) {
      return [];
    }

    return docs
        .whereType<Map<String, dynamic>>()
        .map(LivroBusca.fromJson)
        .toList();
  }

  /// Busca livros populares (mais edições) para exibir na abertura da tela.
  Future<List<LivroBusca>> buscarPopulares({int limite = 50}) async {
    final uri = Uri.https(_host, '/search.json', {
      'q': 'subject:fiction',
      'sort': 'editions',
      'limit': '$limite',
      'fields': 'key,title,author_name,first_publish_year,cover_i,edition_count',
    });

    final dados = await _executarGetJson(uri);
    final docs = dados['docs'] as List?;
    if (docs == null || docs.isEmpty) return [];

    return docs
        .whereType<Map<String, dynamic>>()
        .map(LivroBusca.fromJson)
        .toList();
  }

  /// Busca a ficha detalhada de uma obra pela sua [chave] (ex.: `/works/OL27448W`).
  Future<LivroDetalhe> buscarDetalhes(String chave) async {
    final caminho = chave.startsWith('/') ? '$chave.json' : '/$chave.json';
    final uri = Uri.https(_host, caminho);
    final dados = await _executarGetJson(uri);
    return LivroDetalhe.fromJson(dados);
  }

  /// Executa um GET com timeout de 15s, User-Agent e tratamento de erros.
  Future<Map<String, dynamic>> _executarGetJson(Uri uri) async {
    try {
      final resposta = await _client
          .get(uri, headers: _headers)
          .timeout(_timeout);

      if (resposta.statusCode != 200) {
        throw RespostaInvalidaException(resposta.statusCode);
      }

      final decodificado = jsonDecode(resposta.body);
      if (decodificado is! Map<String, dynamic>) {
        throw RespostaInvalidaException(resposta.statusCode);
      }
      return decodificado;
    } on SocketException {
      throw const SemConexaoException();
    } on TimeoutException {
      throw const SemConexaoException();
    } on FormatException {
      throw const RespostaInvalidaException();
    } on http.ClientException {
      throw const SemConexaoException();
    }
  }
}
