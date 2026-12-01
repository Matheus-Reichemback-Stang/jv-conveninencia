import 'package:flutter_test/flutter_test.dart';
import 'package:jv_comandas/api.dart';

void main() {
  test('formata valores em reais', () {
    expect(reais(25), 'R\$ 25,00');
    expect(reais(9.5), 'R\$ 9,50');
  });

  test('monta o link do cartão com o código aleatório', () {
    expect(linkDoCartao('abc-123'), endsWith('/#/c/abc-123'));
  });

  test('lê um item da API', () {
    final item = Item.fromJson({
      'id': 1,
      'produto': 'Copão de gin tropical',
      'quantidade': 2,
      'precoUnitario': 25.0,
      'subtotal': 50.0,
      'entregue': false,
      'cancelado': false,
      'origem': 'CLIENTE',
      'pedidoEm': '2026-12-04T21:05:00-03:00',
    });
    expect(item.subtotal, 50.0);
    expect(item.origem, 'CLIENTE');
  });
}
