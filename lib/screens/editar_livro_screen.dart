import 'package:flutter/material.dart';

import '../models/livro_busca.dart';
import '../models/livro_estante.dart';
import '../services/estante_service.dart';
import '../widgets/capa_livro.dart';

/// Formulário para salvar um livro novo na estante ou editar nota e status.
class EditarLivroScreen extends StatefulWidget {
  final LivroBusca? livroNovo;
  final LivroEstante? livroExistente;

  const EditarLivroScreen({
    super.key,
    this.livroNovo,
    this.livroExistente,
  }) : assert(
          livroNovo != null || livroExistente != null,
          'Informe livroNovo ou livroExistente.',
        );

  @override
  State<EditarLivroScreen> createState() => _EditarLivroScreenState();
}

class _EditarLivroScreenState extends State<EditarLivroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notaController = TextEditingController();
  final _estanteService = EstanteService();

  late String _status;
  bool _salvando = false;

  bool get _modoEdicao => widget.livroExistente != null;

  @override
  void initState() {
    super.initState();
    if (_modoEdicao) {
      _notaController.text = widget.livroExistente!.nota;
      _status = widget.livroExistente!.status;
    } else {
      _status = 'para_ler';
    }
  }

  @override
  void dispose() {
    _notaController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('Salvar este livro na estante?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    setState(() => _salvando = true);
    try {
      if (_modoEdicao) {
        await _estanteService.atualizar(
          widget.livroExistente!.id,
          nota: _notaController.text,
          status: _status,
        );
      } else {
        await _estanteService.salvar(
          livro: widget.livroNovo!,
          nota: _notaController.text,
          status: _status,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Livro salvo na estante')),
        );
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Não foi possível salvar o livro. Tente novamente.'),
          ),
        );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo = _modoEdicao
        ? widget.livroExistente!.titulo
        : widget.livroNovo!.titulo;
    final autoria = _modoEdicao
        ? widget.livroExistente!.autoria
        : widget.livroNovo!.autoria;
    final capaId = _modoEdicao
        ? widget.livroExistente!.capaId
        : widget.livroNovo!.capaId;

    return Scaffold(
      appBar: AppBar(
        title: Text(_modoEdicao ? 'Editar livro' : 'Adicionar à estante'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CapaLivro(capaId: capaId),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          autoria,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _notaController,
                maxLines: 4,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Por que merece entrar na roda de leitura?',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  final texto = valor?.trim() ?? '';
                  if (texto.isEmpty) {
                    return 'Escreva uma justificativa para o clube.';
                  }
                  if (texto.length < 10) {
                    return 'Escreva pelo menos 10 caracteres.';
                  }
                  if (texto.length > 500) {
                    return 'Limite máximo de 500 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Status de leitura',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment<String>(
                    value: 'para_ler',
                    icon: Icon(Icons.schedule),
                    label: Text('Para ler'),
                  ),
                  ButtonSegment<String>(
                    value: 'lido',
                    icon: Icon(Icons.check_circle_outline),
                    label: Text('Lido'),
                  ),
                ],
                selected: {_status},
                onSelectionChanged: (selecao) {
                  setState(() => _status = selecao.first);
                },
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _salvando ? null : _salvar,
                child: _salvando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
