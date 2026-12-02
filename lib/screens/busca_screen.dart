import 'package:flutter/material.dart';

import '../models/livro_busca.dart';
import '../services/open_library_service.dart';
import '../widgets/capa_livro.dart';
import '../widgets/estado_erro.dart';
import '../widgets/estado_vazio.dart';
import 'detalhe_livro_screen.dart';

/// Tela de busca de livros na API Open Library.
class BuscaScreen extends StatefulWidget {
  const BuscaScreen({super.key});

  @override
  State<BuscaScreen> createState() => _BuscaScreenState();
}

class _BuscaScreenState extends State<BuscaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _termoController = TextEditingController();
  final _api = OpenLibraryService();

  ModoBusca _modo = ModoBusca.titulo;
  String _ultimoTermo = '';

  // Estados da busca: inicial, carregando, erro, sucesso
  bool _buscou = false;
  bool _carregando = true;
  String? _mensagemErro;
  List<LivroBusca> _resultados = [];
  List<LivroBusca> _populares = [];

  @override
  void initState() {
    super.initState();
    _carregarPopulares();
  }

  @override
  void dispose() {
    _termoController.dispose();
    super.dispose();
  }

  Future<void> _carregarPopulares() async {
    if (_populares.isNotEmpty) {
      setState(() {
        _resultados = _populares;
        _carregando = false;
        _mensagemErro = null;
      });
      return;
    }

    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      final livros = await _api.buscarPopulares(limite: 50);
      if (!mounted) return;
      setState(() {
        _populares = livros;
        _resultados = livros;
        _carregando = false;
      });
    } on SemConexaoException {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = 'Sem conexão. Verifique a internet.';
      });
    } on RespostaInvalidaException catch (e) {
      if (!mounted) return;
      final codigo = e.codigoHttp?.toString() ?? 'desconhecido';
      setState(() {
        _carregando = false;
        _mensagemErro = 'O servidor respondeu com erro ($codigo).';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = 'O servidor respondeu com erro (inesperado).';
      });
    }
  }

  Future<void> _pesquisar() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    final termo = _termoController.text.trim();

    setState(() {
      _buscou = true;
      _carregando = true;
      _mensagemErro = null;
      _ultimoTermo = termo;
    });

    try {
      final livros = await _api.buscarLivros(termo, modo: _modo);
      if (!mounted) return;
      setState(() {
        _resultados = livros;
        _carregando = false;
      });
    } on SemConexaoException {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = 'Sem conexão. Verifique a internet.';
      });
    } on RespostaInvalidaException catch (e) {
      if (!mounted) return;
      final codigo = e.codigoHttp?.toString() ?? 'desconhecido';
      setState(() {
        _carregando = false;
        _mensagemErro = 'O servidor respondeu com erro ($codigo).';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = 'O servidor respondeu com erro (inesperado).';
      });
    }
  }

  Widget _construirConteudo() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_mensagemErro != null) {
      return EstadoErro(
        mensagem: _mensagemErro!,
        aoTentarNovamente: _buscou ? _pesquisar : _carregarPopulares,
      );
    }

    if (_resultados.isEmpty) {
      if (!_buscou) {
        return const EstadoVazio(
          icone: Icons.search_rounded,
          mensagem: 'Pesquise um livro por título ou autor.',
        );
      }
      return EstadoVazio(
        icone: Icons.menu_book_outlined,
        mensagem: 'Nenhum livro encontrado para "$_ultimoTermo".',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_buscou)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Pesquise um livro por título ou autor — ou explore os 50 mais populares:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: _resultados.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final livro = _resultados[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CapaLivro(capaId: livro.capaId),
                title: Text(
                  livro.titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      livro.autoria,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (livro.anoPublicacao != null)
                      Text('1ª publicação: ${livro.anoPublicacao}'),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetalheLivroScreen(livro: livro),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _termoController,
                  textInputAction: TextInputAction.search,
                  onFieldSubmitted: (_) => _pesquisar(),
                  decoration: InputDecoration(
                    labelText: 'Buscar livro',
                    hintText: 'Ex.: Dom Casmurro, Tolkien...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Pesquisar',
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: _pesquisar,
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    final texto = valor?.trim() ?? '';
                    if (texto.isEmpty) {
                      return 'Digite um termo para pesquisar.';
                    }
                    if (texto.length < 2) {
                      return 'Digite pelo menos 2 caracteres.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                SegmentedButton<ModoBusca>(
                  segments: ModoBusca.values
                      .map(
                        (modo) => ButtonSegment<ModoBusca>(
                          value: modo,
                          label: Text(modo.rotulo),
                        ),
                      )
                      .toList(),
                  selected: {_modo},
                  onSelectionChanged: (selecao) {
                    final novoModo = selecao.first;
                    if (novoModo == _modo) return;
                    FocusScope.of(context).unfocus();
                    _termoController.clear();
                    _formKey.currentState?.reset();
                    setState(() {
                      _modo = novoModo;
                      _buscou = false;
                      _ultimoTermo = '';
                      _mensagemErro = null;
                    });
                    _carregarPopulares();
                  },
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        Expanded(child: _construirConteudo()),
      ],
    );
  }
}
