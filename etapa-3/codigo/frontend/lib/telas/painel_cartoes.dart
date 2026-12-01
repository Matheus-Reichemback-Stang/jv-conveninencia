import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../api.dart';
import '../comum.dart';

/// Cartões de comanda com o QR Code de cada um (5.2.1 e 5.2.2).
/// Também resolve o cartão perdido: gera um novo QR e o antigo para de funcionar (M11).
class CartoesTela extends StatefulWidget {
  const CartoesTela({super.key});

  @override
  State<CartoesTela> createState() => _CartoesTelaState();
}

class _CartoesTelaState extends State<CartoesTela> {
  List<Cartao>? _cartoes;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final cartoes = await Api.cartoes();
      if (mounted) setState(() => _cartoes = cartoes);
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<void> _abrir(Cartao c) async {
    try {
      await Api.abrirComanda(c.numero);
      await _carregar();
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<void> _novoQr(Cartao c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Gerar novo QR para o cartão ${c.numero}?'),
        content: const Text('Use quando o cartão for perdido. O QR antigo deixa de funcionar e é preciso imprimir um novo cartão.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Gerar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Api.novoCodigo(c.id);
      await _carregar();
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartoes = _cartoes;
    return Scaffold(
      appBar: AppBar(title: const Text('Cartões e QR Codes')),
      drawer: const MenuPainel(),
      body: cartoes == null
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: cartoes.length,
              itemBuilder: (context, i) {
                final c = cartoes[i];
                final livre = c.contaAbertaId == null;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text('Comanda ${c.numero.toString().padLeft(2, '0')}',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Expanded(
                          child: QrImageView(data: linkDoCartao(c.codigoQr), backgroundColor: Colors.white),
                        ),
                        Text(livre ? 'Livre' : 'Em uso'),
                        const SizedBox(height: 6),
                        if (livre)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              TextButton(onPressed: () => _abrir(c), child: const Text('Abrir')),
                              TextButton(onPressed: () => _novoQr(c), child: const Text('Novo QR')),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
