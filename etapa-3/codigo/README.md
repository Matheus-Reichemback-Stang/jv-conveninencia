# Código – Sistema de Comandas com QR Code

Versão inicial (MVP) do sistema planejado na EAP: **API em Kotlin + Spring Boot + PostgreSQL** (`backend/`) e **app web em Flutter** (`frontend/`), com o cardápio do cliente e o painel da sócia.

## Como rodar

### 1. Banco e API (com Docker)

```bash
cd etapa-3/codigo
docker compose up --build
```

A API sobe em `http://localhost:8080`. No primeiro início, o sistema cria o usuário do painel:

- login: `socia`
- senha: `trocar-esta-senha` (defina `APP_ADMIN_SENHA` antes de usar de verdade)

### 1b. Sem Docker

Requisitos: Java 21, Maven 3.9 e PostgreSQL com um banco `comandas` (usuário e senha `comandas`).

```bash
cd etapa-3/codigo/backend
mvn spring-boot:run
```

As tabelas e os dados de exemplo (5 categorias, 13 produtos e 20 cartões) são criados pelo Flyway.

### 2. App web (Flutter 3.22 ou mais novo)

```bash
cd etapa-3/codigo/frontend
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8080
```

- Painel: abra `/#/painel` e entre com o usuário acima.
- Cliente: em **Cartões e QR Codes**, clique em **Abrir** num cartão e leia o QR Code. Ele abre `/#/c/<código>`.
- Para testar no celular, use o IP do computador no lugar de `localhost` (em `API_URL` e na URL do app).

### Testes

```bash
cd etapa-3/codigo/backend && mvn test        # API: fluxo da comanda, login, QR e cardápio (H2 em memória)
cd etapa-3/codigo/frontend && flutter test   # formatação e leitura dos dados
```

O GitHub Actions (`.github/workflows/ci.yml`, na raiz do repositório) roda esses testes e o `flutter analyze` a cada push.

## O que já funciona

| Requisito | Onde |
|---|---|
| RF01/RF02 Cartão com QR Code que abre o cardápio da comanda | `GET /api/publico/comandas/{codigo}` · tela `CardapioTela` |
| RF03 Pedido sem cadastro, com carrinho | `POST /api/publico/comandas/{codigo}/pedidos` |
| RF04 Comandas abertas com total e pendências (atualiza a cada 10 s) | `GET /api/painel/contas` · `ComandasAbertasTela` |
| RF05 Marcar item como entregue | `PATCH /api/painel/itens/{id}/entregue` |
| RF06 Lançamento manual no balcão | `POST /api/painel/contas/{id}/pedidos` |
| RF07/RF08 Fechamento com total automático; o QR para de aceitar pedidos | `POST /api/painel/contas/{id}/fechar` |
| RF09 Login da sócia (token JWT de 12 h) | `POST /api/auth/login` |
| RF10 Cadastro de produtos e retirada do cardápio | `/api/painel/produtos` · `ProdutosTela` |
| RF11 Cliente vê os próprios pedidos | `GET /api/publico/comandas/{codigo}/pedidos` |
| M05 Conta aberta pela atendente e QR com código aleatório | `POST /api/painel/comandas/{numero}/abrir` |
| M10 Cancelar item lançado por engano (sai do total) | `PATCH /api/painel/itens/{id}/cancelar` |
| M11 Cartão perdido: novo QR invalida o antigo | `POST /api/painel/comandas/{id}/novo-codigo` |

Os testes automáticos da API cobrem os casos CT05, CT06, CT07, CT08 e CT13 do plano de testes (`../docs/03-testes.md`).

## Ainda não implementado

- **RNF05 – Contingência sem internet:** o sistema depende de conexão; a caderneta continua como reserva.
- **Divisão de conta (M12):** fora do escopo atual.
- Pagamento e emissão de nota fiscal: continuam fora do sistema, no caixa.

## Estrutura

```
etapa-3/codigo/
├── docker-compose.yml
├── backend/                     API (Kotlin 1.9, Spring Boot 3.3, Java 21)
│   ├── pom.xml
│   └── src/
│       ├── main/kotlin/.../comandas/
│       │   ├── dominio/         entidades do DER (comanda, conta, pedido, item...)
│       │   ├── repositorio/     acesso ao banco (Spring Data JPA)
│       │   ├── servico/         regras: abrir conta, pedir, entregar, cancelar, fechar
│       │   ├── seguranca/       login e token JWT
│       │   └── web/             rotas REST e DTOs
│       ├── main/resources/db/migration/   tabelas e dados iniciais (Flyway)
│       └── test/                testes do fluxo da comanda
└── frontend/                    app web (Flutter)
    └── lib/
        ├── api.dart             chamadas à API e modelos
        ├── main.dart            rotas
        └── telas/               cardápio, meus pedidos, login, comandas, conta, cardápio, cartões
```
