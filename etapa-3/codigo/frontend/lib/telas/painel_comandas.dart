import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../api.dart';
import '../comum.dart';

/// Visão de Comandas Abertas (RF04). Atualiza sozinha a cada 10 segundos.
class ComandasAbertasTela extends StatefulWidget {
  const ComandasAbertasTela({super.key});

  @override
  State<ComandasAbertasTela> createState() => _ComandasAbertasTelaState();
}

class _ComandasAbertasTelaState extends State<ComandasAbertasTela> {
  List<ContaResumo>? _contas;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _carregar();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _carregar());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final contas = await Api.contasAbertas();
      if (mounted) setState(() => _contas = contas);
    } catch (e) {
      _timer?.cancel();
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<void> _abrirComanda() async {
    final campo = TextEditingController();
    final numero = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Abrir comanda'),
        content: TextField(
          controller: campo,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Número do cartão entregue ao cliente'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(campo.text.trim())),
            child: const Text('Abrir'),
          ),
        ],
      ),
    );
    if (numero == null) return;
    try {
      await Api.abrirComanda(numero);
      await _carregar();
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final contas = _contas;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comandas abertas'),
        actions: [IconButton(onPressed: _carregar, icon: const Icon(Icons.refresh))],
      ),
      drawer: const MenuPainel(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirComanda,
        icon: const Icon(Icons.add),
        label: const Text('Abrir comanda'),
      ),
      body: contas == null
          ? const Center(child: CircularProgressIndicator())
          : contas.isEmpty
              ? const Center(child: Text('Nenhuma comanda aberta agora.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: contas.length,
                  itemBuilder: (context, i) => _CartaoConta(conta: contas[i]),
                ),
    );
  }
}

class _CartaoConta extends StatelessWidget {
  final ContaResumo conta;

  const _CartaoConta({required this.conta});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final pendente = conta.itensPendentes > 0;
    return Card(
      color: pendente ? tema.colorScheme.tertiaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/painel/conta/${conta.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Comanda ${conta.numeroComanda.toString().padLeft(2, '0')}', style: tema.textTheme.titleMedium),
              Text('desde ${hora(conta.abertaEm)}', style: tema.textTheme.bodySmall),
              const Spacer(),
              Text(reais(conta.total), style: tema.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(pendente ? '${conta.itensPendentes} para entregar' : 'Tudo entregue'),
            ],
          ),
        ),
      ),
    );
  }
}
