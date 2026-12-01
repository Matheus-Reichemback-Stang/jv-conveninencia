import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Endereço da API. Mude na hora de rodar:
/// flutter run -d chrome --dart-define=API_URL=https://sua-api.com
const String apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080');

/// Endereço público deste app, usado nos QR Codes dos cartões.
/// Se ficar vazio, usa o endereço em que o painel está aberto.
const String appUrlConfigurado = String.fromEnvironment('APP_URL', defaultValue: '');

String linkDoCartao(String codigo) {
  final atual = Uri.base;
  final origem = atual.scheme.startsWith('http') ? atual.origin : '';
  final base = appUrlConfigurado.isNotEmpty ? appUrlConfigurado : origem;
  return '$base/#/c/$codigo';
}

String reais(double valor) => 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';

String hora(DateTime d) {
  final l = d.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
}

DateTime _data(dynamic v) => DateTime.tryParse(v as String) ?? DateTime.now();

// ---------------------------------------------------------------- sessão

/// Guarda o token do painel entre uma visita e outra.
class Sessao {
  String? token;
  String? nome;

  bool get logado => token != null;

  Future<void> carregar() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('token');
    nome = p.getString('nome');
  }

  Future<void> salvar(String novoToken, String novoNome) async {
    token = novoToken;
    nome = novoNome;
    final p = await SharedPreferences.getInstance();
    await p.setString('token', novoToken);
    await p.setString('nome', novoNome);
  }

  Future<void> sair() async {
    token = null;
    nome = null;
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('nome');
  }
}

final sessao = Sessao();

// ---------------------------------------------------------------- modelos

class Produto {
  final int id;
  final int categoriaId;
  final String categoria;
  final String nome;
  final String? descricao;
  final double preco;
  final bool ativo;

  Produto.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        categoriaId = j['categoriaId'] as int,
        categoria = j['categoria'] as String,
        nome = j['nome'] as String,
        descricao = j['descricao'] as String?,
        preco = (j['preco'] as num).toDouble(),
        ativo = j['ativo'] as bool;
}

class Categoria {
  final int id;
  final String nome;

  Categoria.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        nome = j['nome'] as String;
}

class CategoriaCardapio {
  final int id;
  final String nome;
  final List<Produto> produtos;

  CategoriaCardapio.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        nome = j['nome'] as String,
        produtos = (j['produtos'] as List).map((e) => Produto.fromJson(e as Map<String, dynamic>)).toList();
}

class ComandaPublica {
  final int numero;
  final bool contaAberta;
  final List<CategoriaCardapio> cardapio;

  ComandaPublica.fromJson(Map<String, dynamic> j)
      : numero = j['numero'] as int,
        contaAberta = j['contaAberta'] as bool,
        cardapio = (j['cardapio'] as List)
            .map((e) => CategoriaCardapio.fromJson(e as Map<String, dynamic>))
            .toList();
}

class Item {
  final int id;
  final String produto;
  final int quantidade;
  final double precoUnitario;
  final double subtotal;
  final bool entregue;
  final bool cancelado;
  final String origem;
  final DateTime pedidoEm;

  Item.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        produto = j['produto'] as String,
        quantidade = j['quantidade'] as int,
        precoUnitario = (j['precoUnitario'] as num).toDouble(),
        subtotal = (j['subtotal'] as num).toDouble(),
        entregue = j['entregue'] as bool,
        cancelado = j['cancelado'] as bool,
        origem = j['origem'] as String,
        pedidoEm = _data(j['pedidoEm']);
}

class ContaResumo {
  final int id;
  final int numeroComanda;
  final DateTime abertaEm;
  final double total;
  final int itensPendentes;

  ContaResumo.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        numeroComanda = j['numeroComanda'] as int,
        abertaEm = _data(j['abertaEm']),
        total = (j['total'] as num).toDouble(),
        itensPendentes = j['itensPendentes'] as int;
}

class ContaDetalhe {
  final int id;
  final int numeroComanda;
  final DateTime abertaEm;
  final bool fechada;
  final double total;
  final List<Item> itens;

  ContaDetalhe.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        numeroComanda = j['numeroComanda'] as int,
        abertaEm = _data(j['abertaEm']),
        fechada = j['fechadaEm'] != null,
        total = (j['total'] as num).toDouble(),
        itens = (j['itens'] as List).map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();
}

class Cartao {
  final int id;
  final int numero;
  final String codigoQr;
  final bool ativa;
  final int? contaAbertaId;

  Cartao.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        numero = j['numero'] as int,
        codigoQr = j['codigoQr'] as String,
        ativa = j['ativa'] as bool,
        contaAbertaId = j['contaAbertaId'] as int?;
}

// ---------------------------------------------------------------- cliente HTTP

class ApiErro implements Exception {
  final int status;
  final String mensagem;

  ApiErro(this.status, this.mensagem);

  @override
  String toString() => mensagem;
}

class Api {
  static Future<dynamic> _chamar(String metodo, String caminho, {Object? corpo, bool painel = false}) async {
    final uri = Uri.parse('$apiUrl$caminho');
    final cabecalhos = <String, String>{'Content-Type': 'application/json'};
    if (painel && sessao.token != null) {
      cabecalhos['Authorization'] = 'Bearer ${sessao.token}';
    }
    final body = corpo == null ? null : jsonEncode(corpo);

    http.Response r;
    try {
      if (metodo == 'GET') {
        r = await http.get(uri, headers: cabecalhos);
      } else if (metodo == 'POST') {
        r = await http.post(uri, headers: cabecalhos, body: body);
      } else if (metodo == 'PUT') {
        r = await http.put(uri, headers: cabecalhos, body: body);
      } else {
        r = await http.patch(uri, headers: cabecalhos, body: body);
      }
    } catch (_) {
      throw ApiErro(0, 'Sem conexão com o servidor. Verifique a internet.');
    }

    final texto = utf8.decode(r.bodyBytes);
    if (r.statusCode >= 200 && r.statusCode < 300) {
      return texto.isEmpty ? null : jsonDecode(texto);
    }
    var mensagem = 'Erro ${r.statusCode}.';
    try {
      final j = jsonDecode(texto);
      if (j is Map && j['mensagem'] is String) mensagem = j['mensagem'] as String;
    } catch (_) {}
    if (r.statusCode == 401 && painel) mensagem = 'Sessão expirada. Entre novamente.';
    throw ApiErro(r.statusCode, mensagem);
  }

  // ---- cliente (QR Code)
  static Future<ComandaPublica> cardapio(String codigo) async =>
      ComandaPublica.fromJson(await _chamar('GET', '/api/publico/comandas/$codigo'));

  static Future<ContaDetalhe> pedir(String codigo, Map<int, int> carrinho) async => ContaDetalhe.fromJson(
        await _chamar('POST', '/api/publico/comandas/$codigo/pedidos', corpo: {
          'itens': carrinho.entries.map((e) => {'produtoId': e.key, 'quantidade': e.value}).toList(),
        }),
      );

  static Future<ContaDetalhe> meusPedidos(String codigo) async =>
      ContaDetalhe.fromJson(await _chamar('GET', '/api/publico/comandas/$codigo/pedidos'));

  // ---- login
  static Future<void> entrar(String login, String senha) async {
    final j = await _chamar('POST', '/api/auth/login', corpo: {'login': login, 'senha': senha});
    await sessao.salvar(j['token'] as String, j['nome'] as String);
  }

  // ---- painel
  static Future<List<ContaResumo>> contasAbertas() async {
    final lista = await _chamar('GET', '/api/painel/contas', painel: true) as List;
    return lista.map((e) => ContaResumo.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<ContaDetalhe> conta(int id) async =>
      ContaDetalhe.fromJson(await _chamar('GET', '/api/painel/contas/$id', painel: true));

  static Future<void> abrirComanda(int numero) async {
    await _chamar('POST', '/api/painel/comandas/$numero/abrir', painel: true);
  }

  static Future<ContaDetalhe> lancar(int contaId, int produtoId, int quantidade) async => ContaDetalhe.fromJson(
        await _chamar('POST', '/api/painel/contas/$contaId/pedidos', painel: true, corpo: {
          'itens': [
            {'produtoId': produtoId, 'quantidade': quantidade}
          ],
        }),
      );

  static Future<ContaDetalhe> marcarEntregue(int itemId, bool entregue) async => ContaDetalhe.fromJson(
      await _chamar('PATCH', '/api/painel/itens/$itemId/entregue', painel: true, corpo: {'entregue': entregue}));

  static Future<ContaDetalhe> cancelarItem(int itemId) async =>
      ContaDetalhe.fromJson(await _chamar('PATCH', '/api/painel/itens/$itemId/cancelar', painel: true));

  static Future<double> fechar(int contaId) async {
    final j = await _chamar('POST', '/api/painel/contas/$contaId/fechar', painel: true);
    return (j['total'] as num).toDouble();
  }

  static Future<List<Produto>> produtos() async {
    final lista = await _chamar('GET', '/api/painel/produtos', painel: true) as List;
    return lista.map((e) => Produto.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<List<Categoria>> categorias() async {
    final lista = await _chamar('GET', '/api/painel/categorias', painel: true) as List;
    return lista.map((e) => Categoria.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> salvarProduto(int? id, int categoriaId, String nome, String? descricao, double preco) async {
    final corpo = {'categoriaId': categoriaId, 'nome': nome, 'descricao': descricao, 'preco': preco};
    if (id == null) {
      await _chamar('POST', '/api/painel/produtos', painel: true, corpo: corpo);
    } else {
      await _chamar('PUT', '/api/painel/produtos/$id', painel: true, corpo: corpo);
    }
  }

  static Future<void> produtoAtivo(int id, bool ativo) async {
    await _chamar('PATCH', '/api/painel/produtos/$id/ativo', painel: true, corpo: {'ativo': ativo});
  }

  static Future<List<Cartao>> cartoes() async {
    final lista = await _chamar('GET', '/api/painel/comandas', painel: true) as List;
    return lista.map((e) => Cartao.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> novoCodigo(int comandaId) async {
    await _chamar('POST', '/api/painel/comandas/$comandaId/novo-codigo', painel: true);
  }
}
