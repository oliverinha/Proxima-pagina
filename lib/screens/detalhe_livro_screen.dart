import 'package:flutter/material.dart';

import '../models/livro_busca.dart';
import '../models/livro_detalhe.dart';
import '../models/livro_estante.dart';
import '../services/estante_service.dart';
import '../services/open_library_service.dart';
import '../widgets/capa_livro.dart';
import '../widgets/estado_erro.dart';
import 'editar_livro_screen.dart';

/// Tela de ficha detalhada da obra obtida na Open Library.
class DetalheLivroScreen extends StatefulWidget {
  final LivroBusca livro;

  const DetalheLivroScreen({
    super.key,
    required this.livro,
  });

  @override
  State<DetalheLivroScreen> createState() => _DetalheLivroScreenState();
}

class _DetalheLivroScreenState extends State<DetalheLivroScreen> {
  final _api = OpenLibraryService();
  final _estanteService = EstanteService();

  bool _carregando = true;
  String? _mensagemErro;
  LivroDetalhe? _detalhe;
  LivroEstante? _livroNaEstante;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      final resultados = await Future.wait([
        _api.buscarDetalhes(widget.livro.chave),
        _estanteService.buscarPorId(widget.livro.livroId),
      ]);

      if (!mounted) return;
      setState(() {
        _detalhe = resultados[0] as LivroDetalhe;
        _livroNaEstante = resultados[1] as LivroEstante?;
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
        _mensagemErro = 'Não foi possível carregar os detalhes da obra.';
      });
    }
  }

  Future<void> _abrirFormularioEstante() async {
    final salvo = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _livroNaEstante != null
            ? EditarLivroScreen(livroExistente: _livroNaEstante)
            : EditarLivroScreen(livroNovo: widget.livro),
      ),
    );

    if (salvo == true && mounted) {
      final atualizado = await _estanteService.buscarPorId(widget.livro.livroId);
      if (mounted) {
        setState(() => _livroNaEstante = atualizado);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ficha da obra')),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _mensagemErro != null
              ? EstadoErro(
                  mensagem: _mensagemErro!,
                  aoTentarNovamente: _carregarDados,
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: CapaLivro(
                          capaId: widget.livro.capaId,
                          largura: 140,
                          altura: 210,
                          tamanhoGrande: true,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _detalhe?.titulo ?? widget.livro.titulo,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.livro.autoria,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: esquema.primary,
                            ),
                      ),
                      const SizedBox(height: 6),
                      if (_detalhe?.primeiraPublicacao != null ||
                          widget.livro.anoPublicacao != null)
                        Text(
                          '1ª publicação: ${_detalhe?.primeiraPublicacao ?? widget.livro.anoPublicacao}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      const SizedBox(height: 20),
                      if (_livroNaEstante != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: esquema.secondaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.bookmark_added_rounded,
                                color: esquema.onSecondaryContainer,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Já está na sua estante',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: esquema.onSecondaryContainer,
                                  ),
                                ),
                              ),
                              FilledButton.tonal(
                                onPressed: _abrirFormularioEstante,
                                child: const Text('Editar'),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _abrirFormularioEstante,
                            icon: const Icon(Icons.bookmark_add_outlined),
                            label: const Text('Adicionar à estante'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Text(
                        'Descrição',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _detalhe?.descricao ?? 'Descrição não disponível.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (_detalhe != null && _detalhe!.assuntos.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'Assuntos',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _detalhe!.assuntos
                              .map((assunto) => Chip(label: Text(assunto)))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}
