import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'api.dart';
import 'telas/cliente.dart';
import 'telas/painel_cartoes.dart';
import 'telas/painel_comandas.dart';
import 'telas/painel_conta.dart';
import 'telas/painel_login.dart';
import 'telas/painel_produtos.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await sessao.carregar();
  runApp(const JvComandasApp());
}

final _rotas = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final caminho = state.uri.path;
    final areaDoPainel = caminho.startsWith('/painel') && caminho != '/painel/login';
    if (areaDoPainel && !sessao.logado) return '/painel/login';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const InicioTela()),
    // Link do QR Code do cartão: /#/c/<codigo>
    GoRoute(
      path: '/c/:codigo',
      builder: (context, state) => CardapioTela(codigo: state.pathParameters['codigo']!),
    ),
    GoRoute(
      path: '/c/:codigo/pedidos',
      builder: (context, state) => MeusPedidosTela(codigo: state.pathParameters['codigo']!),
    ),
    GoRoute(path: '/painel/login', builder: (context, state) => const LoginTela()),
    GoRoute(path: '/painel', builder: (context, state) => const ComandasAbertasTela()),
    GoRoute(
      path: '/painel/conta/:id',
      builder: (context, state) => ContaTela(contaId: int.parse(state.pathParameters['id']!)),
    ),
    GoRoute(path: '/painel/produtos', builder: (context, state) => const ProdutosTela()),
    GoRoute(path: '/painel/cartoes', builder: (context, state) => const CartoesTela()),
  ],
);

class JvComandasApp extends StatelessWidget {
  const JvComandasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'JV Conveniência',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3C6E00)),
      ),
      routerConfig: _rotas,
    );
  }
}

/// Tela inicial: quem chega sem QR Code vê esta orientação.
class InicioTela extends StatelessWidget {
  const InicioTela({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.qr_code_2, size: 96, color: tema.colorScheme.primary),
              const SizedBox(height: 16),
              Text('JV Conveniência', style: tema.textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text(
                'Leia o QR Code do seu cartão para ver o cardápio e fazer o pedido.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              TextButton.icon(
                onPressed: () => context.go('/painel'),
                icon: const Icon(Icons.lock_outline),
                label: const Text('Sou da equipe (painel)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
