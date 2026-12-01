import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'api.dart';

/// Menu lateral do painel.
class MenuPainel extends StatelessWidget {
  const MenuPainel({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('JV Conveniência', style: Theme.of(context).textTheme.titleLarge),
                Text('Olá, ${sessao.nome ?? ''}'),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Comandas abertas'),
            onTap: () => context.go('/painel'),
          ),
          ListTile(
            leading: const Icon(Icons.restaurant_menu),
            title: const Text('Cardápio'),
            onTap: () => context.go('/painel/produtos'),
          ),
          ListTile(
            leading: const Icon(Icons.qr_code),
            title: const Text('Cartões e QR Codes'),
            onTap: () => context.go('/painel/cartoes'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sair'),
            onTap: () async {
              await sessao.sair();
              if (context.mounted) context.go('/painel/login');
            },
          ),
        ],
      ),
    );
  }
}

/// Mostra o erro da API e, se a sessão expirou, volta para o login.
void mostrarErro(BuildContext context, Object erro) {
  if (erro is ApiErro && erro.status == 401) {
    sessao.sair();
    context.go('/painel/login');
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro.toString())));
}
