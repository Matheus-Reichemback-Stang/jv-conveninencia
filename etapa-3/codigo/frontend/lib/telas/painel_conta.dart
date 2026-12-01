import 'package:flutter/material.dart';

import '../api.dart';
import '../comum.dart';

/// Detalhes da comanda: entregas, lançamento manual, cancelamento e fechamento (RF05 a RF08, M10).
class ContaTela extends StatefulWidget {
  final int contaId;

  const ContaTela({super.key, required this.contaId});

  @override
  State<ContaTela> createState() => _ContaTelaState();
}

class _ContaTelaState extends State<ContaTela> {
  ContaDetalhe? _conta;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _executar(() => Api.conta(widget.contaId)));
  }

  /// Roda uma ação da API e atualiza a tela com a conta devolvida.
  Future<void> _executar(Future<ContaDetalhe> Function() acao) async {
    setState(() => _ocupado = true);
    try {
      final conta = await acao();
      if (mounted) setState(() => _conta = conta);
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _lancarManual() async {
    List<Produto> produtos;
    try {
      produtos = (await Api.produtos()).where((p) => p.ativo).toList();
    } catch (e) {
      if (mounted) mostrarErro(context, e);
      return;
    }
    if (!mounted) return;
    int? produtoId;
    var quantidade = 1;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, atualizar) => AlertDialog(
          title: const Text('Lançar item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Produto'),
                items: [
                  for (final p in produtos)
                    DropdownMenuItem(value: p.id, child: Text('${p.nome} · ${reais(p.preco)}')),
                ],
                onChanged: (v) => atualizar(() => produtoId = v),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: quantidade > 1 ? () => atualizar(() => quantidade--) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text('$quantidade', style: Theme.of(ctx).textTheme.titleLarge),
                  IconButton(
                    onPressed: quantidade < 20 ? () => atualizar(() => quantidade++) : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: produtoId == null ? null : () => Navigator.pop(ctx, true),
              child: const Text('Lançar'),
            ),
          ],
        ),
      ),
    );
    final escolhido = produtoId;
    if (confirmado == true && escolhido != null) {
      await _executar(() => Api.lancar(widget.contaId, escolhido, quantidade));
    }
  }

  Future<void> _cancelar(Item item) async {
    final ok = await _confirmar('Cancelar item?', '${item.quantidade}x ${item.produto} vai sair da conta.');
    if (ok) await _executar(() => Api.cancelarItem(item.id));
  }

  Future<void> _fechar() async {
    final conta = _conta;
    if (conta == null) return;
    final pendentes = conta.itens.where((i) => !i.cancelado && !i.entregue).length;
    final aviso = pendentes > 0 ? '\nAtenção: ainda há $pendentes item(ns) sem entrega.' : '';
    final ok = await _confirmar('Fechar a comanda ${conta.numeroComanda}?', 'Total: ${reais(conta.total)}$aviso');
    if (!ok) return;
    try {
      final total = await Api.fechar(conta.id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Conta fechada'),
          content: Text('Cobrar ${reais(total)}.\nRecolha o cartão ${conta.numeroComanda}: ele já está livre.'),
          actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<bool> _confirmar(String titulo, String texto) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmar')),
        ],
      ),
    );
    return r == true;
  }

  @override
  Widget build(BuildContext context) {
    final conta = _conta;
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(conta == null ? 'Comanda' : 'Comanda ${conta.numeroComanda.toString().padLeft(2, '0')}'),
        actions: [
          IconButton(
            onPressed: () => _executar(() => Api.conta(widget.contaId)),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: conta == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_ocupado) const LinearProgressIndicator(),
                Expanded(
                  child: conta.itens.isEmpty
                      ? const Center(child: Text('Nenhum pedido ainda.'))
                      : ListView(
                          children: [
                            for (final i in conta.itens)
                              ListTile(
                                leading: Checkbox(
                                  value: i.entregue,
                                  onChanged: i.cancelado || _ocupado
                                      ? null
                                      : (v) => _executar(() => Api.marcarEntregue(i.id, v ?? false)),
                                ),
                                title: Text(
                                  '${i.quantidade}x ${i.produto}',
                                  style: i.cancelado
                                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                                      : null,
                                ),
                                subtitle: Text([
                                  hora(i.pedidoEm),
                                  i.origem == 'CLIENTE' ? 'pelo QR Code' : 'lançado no balcão',
                                  if (i.cancelado) 'cancelado',
                                ].join(' · ')),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(reais(i.subtotal)),
                                    IconButton(
                                      tooltip: 'Cancelar item',
                                      onPressed: i.cancelado || _ocupado ? null : () => _cancelar(i),
                                      icon: const Icon(Icons.close),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _ocupado ? null : _lancarManual,
                          icon: const Icon(Icons.add),
                          label: const Text('Lançar item'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _ocupado ? null : _fechar,
                            child: Text('Fechar conta · ${reais(conta.total)}', style: tema.textTheme.titleSmall?.copyWith(color: tema.colorScheme.onPrimary)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
