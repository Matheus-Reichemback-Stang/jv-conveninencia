import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../api.dart';

/// Cardápio aberto pelo QR Code do cartão (RF02 e RF03).
class CardapioTela extends StatefulWidget {
  final String codigo;

  const CardapioTela({super.key, required this.codigo});

  @override
  State<CardapioTela> createState() => _CardapioTelaState();
}

class _CardapioTelaState extends State<CardapioTela> {
  ComandaPublica? _comanda;
  String? _erro;
  bool _enviando = false;
  final Map<int, int> _carrinho = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(_carregar);
  }

  Future<void> _carregar() async {
    setState(() => _erro = null);
    try {
      final c = await Api.cardapio(widget.codigo);
      if (mounted) setState(() => _comanda = c);
    } catch (e) {
      if (mounted) setState(() => _erro = e.toString());
    }
  }

  Map<int, Produto> get _produtos => {
        for (final cat in _comanda?.cardapio ?? <CategoriaCardapio>[])
          for (final p in cat.produtos) p.id: p,
      };

  int get _quantidadeTotal => _carrinho.values.fold(0, (a, b) => a + b);

  double get _valorTotal =>
      _carrinho.entries.fold(0.0, (soma, e) => soma + (_produtos[e.key]?.preco ?? 0) * e.value);

  void _alterar(int produtoId, int delta) {
    setState(() {
      final novo = (_carrinho[produtoId] ?? 0) + delta;
      if (novo <= 0) {
        _carrinho.remove(produtoId);
      } else if (novo <= 20) {
        _carrinho[produtoId] = novo;
      }
    });
  }

  Future<void> _confirmar() async {
    setState(() => _enviando = true);
    try {
      await Api.pedir(widget.codigo, Map.of(_carrinho));
      if (!mounted) return;
      setState(() => _carrinho.clear());
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido enviado! Já já chega na sua mesa.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  void _abrirCarrinho() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, atualizar) {
          final itens = _carrinho.entries.toList();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Seu pedido', style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  for (final e in itens)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${e.value}x ${_produtos[e.key]?.nome ?? ''}'),
                      trailing: Text(reais((_produtos[e.key]?.preco ?? 0) * e.value)),
                    ),
                  const Divider(),
                  Text('Total: ${reais(_valorTotal)}',
                      textAlign: TextAlign.end, style: Theme.of(ctx).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _enviando || _carrinho.isEmpty ? null : _confirmar,
                    child: Text(_enviando ? 'Enviando...' : 'Confirmar pedido'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _comanda;
    return Scaffold(
      appBar: AppBar(
        title: Text(c == null ? 'JV Conveniência' : 'Comanda ${c.numero.toString().padLeft(2, '0')}'),
        actions: [
          if (c != null && c.contaAberta)
            TextButton.icon(
              onPressed: () => context.push('/c/${widget.codigo}/pedidos'),
              icon: const Icon(Icons.receipt_long),
              label: const Text('Meus pedidos'),
            ),
        ],
      ),
      body: _corpo(c),
      bottomNavigationBar: _quantidadeTotal == 0
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                  onPressed: _abrirCarrinho,
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: Text('Ver pedido ($_quantidadeTotal) · ${reais(_valorTotal)}'),
                ),
              ),
            ),
    );
  }

  Widget _corpo(ComandaPublica? c) {
    if (_erro != null) {
      return _Aviso(icone: Icons.error_outline, texto: _erro!, acao: _carregar);
    }
    if (c == null) return const Center(child: CircularProgressIndicator());
    if (!c.contaAberta) {
      return _Aviso(
        icone: Icons.lock_clock,
        texto: 'A comanda ${c.numero} ainda não foi aberta. Chame a atendente para liberar o cartão.',
        acao: _carregar,
      );
    }
    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          for (final cat in c.cardapio) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Text(cat.nome, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final p in cat.produtos)
              ListTile(
                title: Text(p.nome),
                subtitle: Text([if (p.descricao != null) p.descricao!, reais(p.preco)].join(' · ')),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if ((_carrinho[p.id] ?? 0) > 0) ...[
                      IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => _alterar(p.id, -1)),
                      Text('${_carrinho[p.id]}'),
                    ],
                    IconButton(icon: const Icon(Icons.add_circle), onPressed: () => _alterar(p.id, 1)),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Lista do que já foi pedido na comanda (RF11).
class MeusPedidosTela extends StatefulWidget {
  final String codigo;

  const MeusPedidosTela({super.key, required this.codigo});

  @override
  State<MeusPedidosTela> createState() => _MeusPedidosTelaState();
}

class _MeusPedidosTelaState extends State<MeusPedidosTela> {
  late Future<ContaDetalhe> _conta = Api.meusPedidos(widget.codigo);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meus pedidos')),
      body: FutureBuilder<ContaDetalhe>(
        future: _conta,
        builder: (context, snap) {
          if (snap.hasError) {
            return _Aviso(
              icone: Icons.error_outline,
              texto: snap.error.toString(),
              acao: () async {
                setState(() => _conta = Api.meusPedidos(widget.codigo));
              },
            );
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final conta = snap.data!;
          return RefreshIndicator(
            onRefresh: () async {
              final nova = Api.meusPedidos(widget.codigo);
              setState(() => _conta = nova);
              await nova;
            },
            child: ListView(
              children: [
                for (final i in conta.itens)
                  ListTile(
                    title: Text(
                      '${i.quantidade}x ${i.produto}',
                      style: i.cancelado ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
                    ),
                    subtitle: Text(i.cancelado ? 'Cancelado' : (i.entregue ? 'Entregue' : 'Preparando')),
                    trailing: Text(reais(i.subtotal)),
                  ),
                const Divider(),
                ListTile(
                  title: const Text('Total até agora'),
                  trailing: Text(reais(conta.total), style: Theme.of(context).textTheme.titleMedium),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('O pagamento é feito no caixa, ao entregar o cartão.'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  final IconData icone;
  final String texto;
  final Future<void> Function() acao;

  const _Aviso({required this.icone, required this.texto, required this.acao});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56),
            const SizedBox(height: 12),
            Text(texto, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: acao, child: const Text('Tentar de novo')),
          ],
        ),
      ),
    );
  }
}
