import 'package:flutter/material.dart';

import '../models/livro_estante.dart';
import '../services/estante_service.dart';
import '../widgets/capa_livro.dart';
import '../widgets/estado_erro.dart';
import '../widgets/estado_vazio.dart';
import 'editar_livro_screen.dart';

/// Filtros disponíveis na tela Minha Estante.
enum _FiltroEstante { todos, paraLer, lido }

/// Tela que exibe em tempo real os livros salvos pelo usuário no Firestore.
class EstanteScreen extends StatefulWidget {
  const EstanteScreen({super.key});

  @override
  State<EstanteScreen> createState() => _EstanteScreenState();
}

class _EstanteScreenState extends State<EstanteScreen> {
  final _estanteService = EstanteService();
  _FiltroEstante _filtro = _FiltroEstante.todos;

  Future<void> _confirmarExclusao(LivroEstante livro) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover livro'),
        content: Text('Deseja remover "${livro.titulo}" da sua estante?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await _estanteService.excluir(livro.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Livro removido')),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Não foi possível remover o livro.'),
          ),
        );
    }
  }

  List<LivroEstante> _aplicarFiltro(List<LivroEstante> livros) {
    switch (_filtro) {
      case _FiltroEstante.todos:
        return livros;
      case _FiltroEstante.paraLer:
        return livros.where((l) => !l.foiLido).toList();
      case _FiltroEstante.lido:
        return livros.where((l) => l.foiLido).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Todos'),
                selected: _filtro == _FiltroEstante.todos,
                onSelected: (_) => setState(() => _filtro = _FiltroEstante.todos),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Para ler'),
                selected: _filtro == _FiltroEstante.paraLer,
                onSelected: (_) =>
                    setState(() => _filtro = _FiltroEstante.paraLer),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Lido'),
                selected: _filtro == _FiltroEstante.lido,
                onSelected: (_) => setState(() => _filtro = _FiltroEstante.lido),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: StreamBuilder<List<LivroEstante>>(
            stream: _estanteService.listar(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const EstadoErro(
                  mensagem: 'Não foi possível carregar sua estante.',
                );
              }

              final todosLivros = snapshot.data ?? [];
              if (todosLivros.isEmpty) {
                return const EstadoVazio(
                  icone: Icons.bookmarks_outlined,
                  mensagem: 'Sua estante está vazia. Busque um livro para começar.',
                );
              }

              final filtrados = _aplicarFiltro(todosLivros);
              if (filtrados.isEmpty) {
                return const EstadoVazio(
                  icone: Icons.filter_list_off,
                  mensagem: 'Nenhum livro encontrado para este filtro.',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: filtrados.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final livro = filtrados[index];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditarLivroScreen(livroExistente: livro),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CapaLivro(capaId: livro.capaId),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    livro.titulo,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    livro.autoria,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    livro.nota,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Chip(
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: livro.foiLido
                                        ? Colors.green.withValues(alpha: 0.15)
                                        : esquema.primaryContainer,
                                    label: Text(
                                      livro.statusLabel,
                                      style: TextStyle(
                                        color: livro.foiLido
                                            ? Colors.green.shade800
                                            : esquema.onPrimaryContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(
                                  tooltip: livro.foiLido
                                      ? 'Marcar como Para ler'
                                      : 'Marcar como Lido',
                                  icon: Icon(
                                    livro.foiLido
                                        ? Icons.check_circle
                                        : Icons.check_circle_outline,
                                    color: livro.foiLido
                                        ? Colors.green.shade700
                                        : esquema.primary,
                                  ),
                                  onPressed: () =>
                                      _estanteService.alternarStatus(livro),
                                ),
                                IconButton(
                                  tooltip: 'Remover da estante',
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: esquema.error,
                                  ),
                                  onPressed: () => _confirmarExclusao(livro),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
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
}
