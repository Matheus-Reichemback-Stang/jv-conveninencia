import 'package:flutter/material.dart';

import '../api.dart';
import '../comum.dart';

/// Cadastro do cardápio pela sócia (RF10). Desativar tira o produto do cardápio do cliente.
class ProdutosTela extends StatefulWidget {
  const ProdutosTela({super.key});

  @override
  State<ProdutosTela> createState() => _ProdutosTelaState();
}

class _ProdutosTelaState extends State<ProdutosTela> {
  List<Produto>? _produtos;
  List<Categoria> _categorias = [];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final produtos = await Api.produtos();
      final categorias = await Api.categorias();
      if (mounted) {
        setState(() {
          _produtos = produtos;
          _categorias = categorias;
        });
      }
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<void> _alternar(Produto p, bool ativo) async {
    try {
      await Api.produtoAtivo(p.id, ativo);
      await _carregar();
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  Future<void> _editar([Produto? p]) async {
    if (_categorias.isEmpty) return;
    final nome = TextEditingController(text: p?.nome ?? '');
    final descricao = TextEditingController(text: p?.descricao ?? '');
    final preco = TextEditingController(text: p == null ? '' : p.preco.toStringAsFixed(2).replaceAll('.', ','));
    var categoriaId = p?.categoriaId ?? _categorias.first.id;

    final salvar = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, atualizar) => AlertDialog(
          title: Text(p == null ? 'Novo produto' : 'Editar produto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  value: categoriaId,
                  decoration: const InputDecoration(labelText: 'Categoria'),
                  items: [for (final c in _categorias) DropdownMenuItem(value: c.id, child: Text(c.nome))],
                  onChanged: (v) => atualizar(() => categoriaId = v ?? categoriaId),
                ),
                TextField(controller: nome, decoration: const InputDecoration(labelText: 'Nome')),
                TextField(controller: descricao, decoration: const InputDecoration(labelText: 'Descrição (opcional)')),
                TextField(
                  controller: preco,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Preço (R\$)', hintText: '12,50'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salvar')),
          ],
        ),
      ),
    );
    if (salvar != true) return;

    final texto = preco.text.trim();
    // Aceita "12,50" e "12.50"
    final normalizado = texto.contains(',') ? texto.replaceAll('.', '').replaceAll(',', '.') : texto;
    final valor = double.tryParse(normalizado);
    if (nome.text.trim().isEmpty || valor == null || valor < 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha nome e preço válidos.')));
      }
      return;
    }
    try {
      final desc = descricao.text.trim();
      await Api.salvarProduto(p?.id, categoriaId, nome.text.trim(), desc.isEmpty ? null : desc, valor);
      await _carregar();
    } catch (e) {
      if (mounted) mostrarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final produtos = _produtos;
    return Scaffold(
      appBar: AppBar(title: const Text('Cardápio')),
      drawer: const MenuPainel(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editar(),
        icon: const Icon(Icons.add),
        label: const Text('Novo produto'),
      ),
      body: produtos == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                for (final p in produtos)
                  ListTile(
                    onTap: () => _editar(p),
                    title: Text(p.nome),
                    subtitle: Text('${p.categoria} · ${reais(p.preco)}${p.ativo ? '' : ' · fora do cardápio'}'),
                    trailing: Switch(value: p.ativo, onChanged: (v) => _alternar(p, v)),
                  ),
              ],
            ),
    );
  }
}
