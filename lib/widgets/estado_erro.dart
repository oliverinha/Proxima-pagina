import 'package:flutter/material.dart';

/// Widget reutilizável para exibir estados de erro com botão de nova tentativa.
class EstadoErro extends StatelessWidget {
  final String mensagem;
  final VoidCallback? aoTentarNovamente;

  const EstadoErro({
    super.key,
    required this.mensagem,
    this.aoTentarNovamente,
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
              Icons.wifi_off_rounded,
              size: 56,
              color: esquema.error,
            ),
            const SizedBox(height: 16),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (aoTentarNovamente != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: aoTentarNovamente,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
