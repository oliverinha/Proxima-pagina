import 'package:flutter/material.dart';

/// Widget reutilizável para exibir estados vazios ou iniciais com ícone e mensagem.
class EstadoVazio extends StatelessWidget {
  final IconData icone;
  final String mensagem;

  const EstadoVazio({
    super.key,
    required this.icone,
    required this.mensagem,
  });

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icone,
              size: 56,
              color: esquema.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
