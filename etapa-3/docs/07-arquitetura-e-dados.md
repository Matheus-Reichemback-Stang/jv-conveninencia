# Arquitetura e modelo de dados

## Arquitetura (EAP 2.2.4)

![Arquitetura](../diagramas/04-arquitetura.png)

- **Front-end:** Flutter Web, com o cardápio do cliente e o painel da atendente no navegador (sem instalar aplicativo).
- **Back-end:** API REST em Kotlin + Spring Boot (Maven), com Spring Web, Spring Data JPA e login das atendentes.
- **Banco:** PostgreSQL.
- **Dispositivos na JV:** celular do cliente, celular ou tablet da área de preparo e cartões com QR Code.

## Modelo de dados (EAP 2.2.3)

![DER](../diagramas/03-der.png)

| Entidade | Para que serve |
|---|---|
| USUARIO | Sócia que acessa o painel (login e senha) |
| CATEGORIA / PRODUTO | Cardápio com preços |
| COMANDA | Cartão físico: número e código aleatório do QR Code |
| CONTA | Visita de um cliente com o cartão: aberta pela atendente na entrega do cartão e encerrada no fechamento |
| PEDIDO / ITEM_PEDIDO | O que foi pedido, por quem (cliente ou lançamento manual) e se já foi entregue |

**Decisão da Etapa 3 (melhoria M05):** separar o cartão (COMANDA) da visita (CONTA). Assim, o QR Code não depende do número sequencial, que poderia ser trocado no endereço, e um cliente que já saiu não consegue pedir na conta do próximo.

**Privacidade (LGPD):** o sistema não pede nome nem telefone do cliente. Os únicos dados pessoais guardados são o login da sócia.

## Outros diagramas

- [Casos de uso](../diagramas/01-casos-de-uso.png)
- [Fluxo do atendimento com QR Code](../diagramas/02-fluxo-atendimento-qr.png)
- [EAP](../diagramas/05-eap.png)
