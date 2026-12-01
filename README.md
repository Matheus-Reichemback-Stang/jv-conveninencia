# JV Conveniência – EAP de implantação do Sistema de Comandas com QR Code

Projeto de Extensão · Laboratório de Software I · 4º período de ADS · Prof. Rodrigo Tomazi · 2026

<p align="center">
  <a href="https://youtu.be/f7laxVHae20">
    <img src="etapa-3/video/thumbnail.png" alt="Vídeo de apresentação: JV Conveniência, da caderneta ao QR Code" width="820">
  </a>
</p>

<p align="center">
  <b>▶ <a href="https://youtu.be/f7laxVHae20">Assista ao vídeo de apresentação no YouTube</a></b> (cerca de 2 min)<br>
  <sub>Também no repositório: <a href="etapa-3/video/apresentacao-jv-final.mp4">vídeo final (MP4)</a> · <a href="etapa-3/video/demo-sistema.mp4">demonstração do sistema (MP4)</a></sub>
</p>

## Equipe

| Integrante | RA |
|---|---|
| Katriel Alves da Silva | 60008666 |
| Matheus Reichemback Stang | 60008208 |
| Matheus Strach Renk | 60011028 |
| Jhonatan Fermino da Silva | 60005053 |
| Bruno Oliveira da Cruz | 60002791 |

## O projeto

A JV Conveniência é um negócio de bairro de uma sócia, com apenas duas pessoas no atendimento, e controla pedidos e contas em uma caderneta de papel. O projeto planeja a implantação de um **sistema web de comandas com QR Code**: o cliente pede pelo celular a partir do cartão da mesa, a atendente acompanha as comandas abertas, marca as entregas e fecha a conta com o total calculado automaticamente.

| Etapa | Entrega | Situação |
|---|---|---|
| 1 | Definição do sistema, escopo e atores | Concluída |
| 2 | EAP (6 fases, 17 entregas, 76 pacotes, 219 h) no ClickUp | Concluída |
| 3 | Testes, validação, plano de gestão, melhorias e relatório final | Concluída |

> **Situação (dezembro de 2026):** a EAP está completa no ClickUp e a pasta `etapa-3/codigo/` traz a **versão inicial (MVP)** do sistema: API em Kotlin + Spring Boot + PostgreSQL e app web em Flutter. A implantação na JV (fase 5 da EAP) ainda não começou. Veja como rodar em [`etapa-3/codigo/README.md`](etapa-3/codigo/README.md).

## Estrutura

```
jv-conveniencia-eap/
├── README.md
├── .github/workflows/ci.yml        compila e testa o código a cada push
├── etapa-1/                        definição do sistema
│   ├── etapa1-definicao-de-escopo.pdf
│   └── empreendedorismo-estudo-de-caso.pdf
├── etapa-2/                        projeto e estruturação da EAP
│   ├── etapa2-projeto-e-estruturacao-da-eap.pdf
│   └── eap/                        76 pacotes exportados do ClickUp (CSV) e dicionário da EAP
└── etapa-3/                        teste, validação e relatório final
    ├── etapa3-relatorio-final.pdf
    ├── etapa3-apresentacao.pdf
    ├── etapa3-formulario-validacao-clickup.pdf
    ├── empreendedorismo-swot-de-negocio.pdf
    ├── empreendedorismo-social.pdf
    ├── docs/                       plano de gestão, requisitos, testes, boas práticas, ferramenta, melhorias, arquitetura
    ├── diagramas/                  casos de uso, fluxo QR, DER, arquitetura e EAP
    ├── video/                      vídeo de apresentação final, demonstração do sistema e capa
    └── codigo/                     API (Kotlin + Spring Boot) e app web (Flutter)
```

## Resultados da Etapa 3

- **Verificação da EAP:** 8 testes aprovados, 1 parcial e 4 reprovados (na primeira rodada, em 30/11, eram 7, 1 e 5; o teste de status passou depois da atualização de 01/12). A estrutura está correta; falta o controle da execução (responsáveis, datas, dependências e marcos).
- **Andamento no ClickUp (01/12/2026):** 40 tarefas concluídas, 11 em andamento, 6 em planejamento e 19 a fazer (118 h de 219 h concluídas, 54%). A coluna `status_clickup_01_12_2026` do CSV da EAP mostra o status de cada pacote.
- **Requisitos:** 13 completos, 3 parciais e 1 não atendido no planejamento (16 de 17 com pacote na EAP).
- **Ferramenta:** 6 de 8 testes funcionais aprovados no ClickUp. Na validação com o formulário, a sócia deu média 3,6 e a equipe 3,84: aplicável com ajuste (`etapa-3/docs/05`).
- **Teste de cenário:** uma sexta à noite em 12 passos, com 8 cobertos, 1 parcial e 3 lacunas (`etapa-3/docs/03`).
- **Melhorias:** 12 propostas, 7 de prioridade alta (`etapa-3/docs/06`).

## Links

- EAP no ClickUp: https://app.clickup.com/90171483605/v/s/1600210000000521 (acesso pelo workspace da disciplina)
- Vídeo de apresentação (YouTube): https://youtu.be/f7laxVHae20

## Como editar os diagramas

Os arquivos `.mmd` estão em Mermaid. Para gerar as imagens: `mmdc -i etapa-3/diagramas/03-der.mmd -o etapa-3/diagramas/03-der.png -c etapa-3/diagramas/mermaid-config.json`.

## Como rodar o sistema

Requisitos: **Java 21**, **Maven 3.9+**, **Flutter 3.22+** e **Docker** (opcional, mas mais fácil para o banco).

### Back-end (API + banco PostgreSQL)

**Opção 1 – com Docker (sobe o banco e a API juntos):**

```bash
cd etapa-3/codigo
docker compose up --build
```

**Opção 2 – sem Docker (PostgreSQL instalado na máquina):**

```bash
# 1. Criar o banco e o usuário (uma vez só)
#    No Linux, se o comando pedir senha, use: sudo -u postgres psql -c "..."
psql -U postgres -c "CREATE USER comandas WITH PASSWORD 'comandas';"
psql -U postgres -c "CREATE DATABASE comandas OWNER comandas;"

# 2. Rodar a API (as tabelas e os dados de exemplo são criados sozinhos pelo Flyway)
cd etapa-3/codigo/backend
mvn spring-boot:run
```

A API fica em `http://localhost:8080`. O usuário do painel criado no primeiro início é **`socia`**, com a senha **`trocar-esta-senha`**. Para usar de verdade, defina outra senha e outro segredo antes de subir:

```bash
export APP_ADMIN_SENHA="uma-senha-forte"
export APP_JWT_SEGREDO="um-segredo-aleatorio-com-pelo-menos-32-caracteres"
```

**Testes da API:**

```bash
cd etapa-3/codigo/backend
mvn test
```

### Front-end (app web em Flutter)

Com a API rodando, em outro terminal:

```bash
cd etapa-3/codigo/frontend
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8080
```

- **Painel da sócia:** abra `/#/painel` no endereço que o Flutter mostrar e entre com o usuário acima.
- **Cliente:** no painel, vá em **Cartões e QR Codes**, clique em **Abrir** num cartão e leia o QR Code (ou abra o link `/#/c/<código>`).
**Testar no celular (mesma rede Wi-Fi):** troque `192.168.0.10` pelo IP do computador.

```bash
# Back-end: liberar o acesso vindo do IP do computador (antes de subir a API)
export APP_CORS_ORIGENS="http://localhost:*,http://192.168.0.10:*"

# Front-end: servir o app para a rede, em vez de abrir só no Chrome
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 5000 --dart-define=API_URL=http://192.168.0.10:8080
```

No celular, abra `http://192.168.0.10:5000/#/painel` ou leia o QR Code de um cartão.

**Testes e análise do app:**

```bash
cd etapa-3/codigo/frontend
flutter analyze
flutter test
```

**Gerar a versão para publicar (pasta `build/web`):**

```bash
flutter build web --dart-define=API_URL=https://endereco-da-api --dart-define=APP_URL=https://endereco-do-app
```
