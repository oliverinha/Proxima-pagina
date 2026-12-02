import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'busca_screen.dart';
import 'estante_screen.dart';

/// Tela principal após autenticação, com navegação entre Buscar e Minha Estante.
class HomeScreen extends StatelessWidget {
  final ValueNotifier<int> abaAtual;

  const HomeScreen({
    super.key,
    required this.abaAtual,
  });

  Future<void> _confirmarSaida(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text('Deseja encerrar sua sessão no Próxima Página?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await AuthService().sair();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: abaAtual,
      builder: (context, indice, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Próxima Página'),
            actions: [
              IconButton(
                tooltip: 'Sair',
                icon: const Icon(Icons.logout),
                onPressed: () => _confirmarSaida(context),
              ),
            ],
          ),
          body: IndexedStack(
            index: indice,
            children: const [
              BuscaScreen(),
              EstanteScreen(),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: indice,
            onTap: (novoIndice) => abaAtual.value = novoIndice,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'Buscar',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_book_rounded),
                label: 'Minha Estante',
              ),
            ],
          ),
        );
      },
    );
  }
}
