# Dicionário da EAP – JV Conveniência

Exportado do espaço “JV Conveniência | EAP” no ClickUp (leitura em 30/11/2026; status atualizado em 01/12/2026). Total: 6 fases, 17 entregas, 76 pacotes e 219 h estimadas.

## 1. Gerenciamento do Projeto (23,5 h)

### 1.1 Iniciação

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 1.1.1 | Reunião de abertura (kickoff) com as sócias da JV | 1 | Alta | com-a-jv, gestão | Apresentar a equipe, o objetivo do projeto e como vai funcionar o sistema de comandas com QR Code. |
| 1.1.2 | Validar o escopo do sistema com a JV | 2 | Alta | com-a-jv, gestão | Revisar com as sócias o escopo definido na Etapa 1 (autoatendimento pelo QR Code, painel de comandas, controle de entregas e fechamento) e confirmar o que entra e o que fica de fora. |
| 1.1.3 | Definir papéis da equipe | 0,5 | Normal | gestão | Definir o líder do grupo e os responsáveis por banco de dados, back-end, front-end, testes e documentação. |
| 1.1.4 | Registrar contatos e canal de comunicação com a JV | 0,5 | Baixa | com-a-jv, gestão | Combinar com as sócias o canal principal (WhatsApp) e os melhores horários para reuniões e visitas, fora do horário de pico. |

### 1.2 Planejamento

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 1.2.1 | Elaborar a EAP do projeto | 4 | Alta | gestão | Montar a Estrutura Analítica do Projeto dividida em fases (pastas), entregas (listas) e pacotes de trabalho (tarefas). |
| 1.2.2 | Pesquisar e comparar ferramentas de gestão de projetos | 4 | Alta | gestão | Comparar ClickUp, Trello, Jira e Asana considerando plano gratuito, facilidade de uso, visões (lista, quadro, Gantt) e colaboração com a empresa parceira. |
| 1.2.3 | Configurar o ClickUp para a EAP | 3 | Alta | gestão | Criar o espaço, as pastas, as listas, os status das tarefas e as visões (Lista, Quadro e Gantt) que serão usadas para controlar a EAP. |
| 1.2.4 | Definir o cronograma das entregas | 2 | Normal | gestão | Estimar a duração das tarefas e definir a ordem e as dependências entre as fases do projeto. |
| 1.2.5 | Levantar os riscos do projeto | 2 | Normal | gestão | Listar os principais riscos (internet instável no local, resistência à mudança da caderneta, atraso no desenvolvimento, clientes sem leitor de QR Code) e como tratar cada um. |
| 1.2.6 | Definir o plano de comunicação | 1 | Baixa | gestão | Definir como a equipe e a JV vão se comunicar: reuniões da equipe, visitas à JV, uso do WhatsApp e comentários no ClickUp. |

### 1.3 Monitoramento e Controle

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 1.3.1 | Reunião semanal de acompanhamento da equipe | 1 | Normal | gestão | Revisar o que foi feito, o que está atrasado e os próximos passos, usando a visão de Quadro do ClickUp. |
| 1.3.2 | Manter os status das tarefas atualizados no ClickUp | 0,5 | Normal | gestão | Cada integrante atualiza o status das suas tarefas (A fazer, Em andamento, Concluído) para o progresso da EAP ficar sempre visível. |
| 1.3.3 | Registrar os feedbacks da JV | 1 | Normal | com-a-jv, gestão | Registrar como comentários no ClickUp os retornos das sócias em cada visita ou demonstração e transformar em tarefas o que precisar de ajuste. |
| 1.3.4 | Acompanhar riscos e problemas | 1 | Normal | gestão | Revisar a lista de riscos e registrar os problemas que acontecerem durante o projeto com a ação tomada. |

## 2. Análise e Projeto do Sistema (31 h)

### 2.1 Levantamento de Requisitos

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 2.1.1 | Observar o atendimento da JV no horário de pico | 3 | Normal | com-a-jv, requisitos | Acompanhar presencialmente como os pedidos são anotados na caderneta e onde acontecem os erros e atrasos. |
| 2.1.2 | Entrevistar as sócias sobre o processo atual | 1 | Normal | com-a-jv, requisitos | Entender como é feito hoje o registro do cliente, dos itens consumidos, da entrega e do fechamento da conta. |
| 2.1.3 | Levantar o cardápio atual (produtos e preços) | 1 | Normal | com-a-jv, requisitos | Listar drinks, copões, cervejas, espetinhos e salgados com seus preços e categorias. |
| 2.1.4 | Documentar os requisitos funcionais | 3 | Alta | requisitos | Ex.: cliente abre o cardápio pelo QR Code; faz pedido sem cadastro; atendente vê comandas abertas; marca item como entregue; faz lançamento manual; fecha a comanda com total automático. |
| 2.1.5 | Documentar os requisitos não funcionais | 2 | Normal | requisitos | Ex.: funcionar no navegador do celular sem instalar app; telas simples para uso por duas pessoas; resposta rápida no horário de pico; acesso ao painel protegido por login. |
| 2.1.6 | Validar os requisitos com a JV | 1 | Alta | com-a-jv, requisitos | Apresentar a lista de requisitos para as sócias e ajustar o que for necessário. |

### 2.2 Modelagem do Sistema

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 2.2.1 | Diagrama de casos de uso | 2 | Normal | modelagem | Atores: Cliente e Atendente (sócias). Casos de uso: consultar cardápio, fazer pedido, ver comandas abertas, marcar entrega, lançar item manualmente e fechar comanda. |
| 2.2.2 | Fluxo do atendimento com QR Code | 2 | Normal | modelagem | Desenhar o fluxo completo: cliente recebe o cartão → lê o QR Code → faz o pedido → atendente prepara e entrega → cliente devolve o cartão → comanda é fechada e liberada. |
| 2.2.3 | Modelo entidade-relacionamento (DER) | 3 | Alta | modelagem | Entidades principais: Usuario, Categoria, Produto, Comanda, Pedido e ItemPedido. |
| 2.2.4 | Definir a arquitetura do sistema | 2 | Alta | modelagem | Front-end em Flutter Web (cardápio do cliente e painel do atendente), API REST em Kotlin + Spring Boot (Maven) e banco de dados PostgreSQL. |

### 2.3 Protótipos de Tela

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 2.3.1 | Protótipo das telas do cliente (cardápio, carrinho e confirmação) | 4 | Normal | ux-ui | Telas que o cliente vê no celular ao ler o QR Code, com o número da comanda já identificado. |
| 2.3.2 | Protótipo das telas do atendente (comandas abertas e detalhes) | 6 | Normal | ux-ui | Visão de Comandas Abertas com valores e visão de Detalhes e Controle de Entregas, incluindo lançamento manual e fechamento. |
| 2.3.3 | Validar os protótipos com a JV | 1 | Alta | com-a-jv, ux-ui | Mostrar os protótipos para as sócias e coletar sugestões antes de começar o desenvolvimento. |

## 3. Desenvolvimento (96 h)

### 3.1 Banco de Dados (PostgreSQL)

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 3.1.1 | Criar o banco de dados e as tabelas | 3 | Alta | postgresql | Criar no PostgreSQL as tabelas usuario, categoria, produto, comanda, pedido e item_pedido conforme o DER. |
| 3.1.2 | Script de carga inicial | 2 | Normal | postgresql | Inserir as categorias, os produtos do cardápio e as comandas numeradas (uma para cada cartão físico). |

### 3.2 Back-end (Kotlin + Spring + Maven)

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 3.2.1 | Criar o projeto Spring Boot com Kotlin e Maven | 2 | Alta | kotlin-spring | Criar o projeto com as dependências Spring Web, Spring Data JPA e driver do PostgreSQL e configurar a conexão com o banco. |
| 3.2.2 | Entidades e repositórios (JPA) | 4 | Alta | kotlin-spring | Mapear as entidades Usuario, Categoria, Produto, Comanda, Pedido e ItemPedido e criar os repositórios. |
| 3.2.3 | API do cardápio (CRUD de produtos) | 6 | Alta | kotlin-spring | Endpoints para listar o cardápio por categoria e para cadastrar, editar e desativar produtos. |
| 3.2.4 | API de pedidos do cliente | 6 | Urgente | kotlin-spring | Endpoint que recebe o pedido feito pelo celular do cliente vinculado ao número da comanda do QR Code. |
| 3.2.5 | API de comandas | 8 | Urgente | kotlin-spring | Endpoints para listar comandas abertas com valor, ver os detalhes de uma comanda e fazer lançamento manual de itens pelo atendente. |
| 3.2.6 | Marcar item como entregue | 2 | Urgente | kotlin-spring | Endpoint para alterar o status de um item do pedido para entregue. |
| 3.2.7 | Fechamento da comanda com total automático | 4 | Urgente | kotlin-spring | Calcular o total da comanda automaticamente, encerrar a comanda e deixá-la livre para o próximo cliente. |
| 3.2.8 | Login simples para os atendentes | 6 | Alta | kotlin-spring | Autenticação com usuário e senha para proteger o painel de comandas (o cliente não precisa de login). |

### 3.3 Front-end Cliente - Cardápio Digital (Flutter)

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 3.3.1 | Criar o projeto Flutter Web | 2 | Alta | flutter | Estrutura do projeto, rotas e configuração da comunicação com a API. |
| 3.3.2 | Tela do cardápio aberta pelo QR Code | 8 | Urgente | flutter | A rota recebe o número da comanda pelo link do QR Code e mostra os produtos por categoria. |
| 3.3.3 | Carrinho e confirmação do pedido | 8 | Urgente | flutter | Adicionar e remover itens, ver o total do carrinho e confirmar o pedido sem precisar de cadastro. |
| 3.3.4 | Tela "Meus pedidos" da comanda | 4 | Baixa | flutter | Mostrar ao cliente os itens já pedidos na comanda, o status de entrega e o valor parcial. |

### 3.4 Front-end Atendente - Painel de Comandas (Flutter)

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 3.4.1 | Tela de login do atendente | 3 | Alta | flutter | Acesso ao painel com usuário e senha das sócias. |
| 3.4.2 | Visão de Comandas Abertas | 8 | Urgente | flutter | Lista das comandas ativas com número e valor atual, atualizada automaticamente a cada poucos segundos para mostrar os novos pedidos. |
| 3.4.3 | Detalhes da comanda e controle de entregas | 6 | Urgente | flutter | Ver os itens da comanda e marcar cada produto como entregue (✔). |
| 3.4.4 | Lançamento manual rápido de itens | 4 | Alta | flutter | Permitir que o atendente adicione itens na comanda para clientes que pedirem direto no balcão. |
| 3.4.5 | Tela de fechamento da comanda | 4 | Urgente | flutter | Mostrar o total calculado automaticamente, confirmar o pagamento e encerrar a comanda. |
| 3.4.6 | Tela de cadastro de produtos | 6 | Normal | flutter | Permitir que as sócias cadastrem e editem produtos e preços do cardápio sem depender da equipe. |

## 4. Testes e Homologação (31,5 h)

### 4.1 Testes do Sistema

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 4.1.1 | Testar os endpoints da API no Postman | 4 | Normal | testes | Testar cada endpoint com casos de sucesso e de erro (comanda inexistente, produto inativo, comanda já fechada). |
| 4.1.2 | Testar as telas no celular e no tablet | 3 | Normal | testes | Verificar se as telas funcionam bem no navegador do celular do cliente e no dispositivo do atendente. |
| 4.1.3 | Testar o fluxo completo da comanda | 3 | Urgente | testes | Simular do início ao fim: ler o QR Code, fazer pedidos, marcar entregas, lançar item manual e fechar a comanda conferindo o total. |
| 4.1.4 | Simular o horário de pico | 2 | Alta | testes | Equipe fazendo pedidos ao mesmo tempo em várias comandas para ver se o painel continua rápido e sem erros. |
| 4.1.5 | Corrigir os bugs encontrados | 8 | Alta | testes | Registrar cada bug como subtarefa e corrigir antes da homologação. |

### 4.2 Homologação com a JV

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 4.2.1 | Demonstrar o sistema para as sócias | 1 | Normal | com-a-jv, homologação | Apresentar o funcionamento do cardápio do cliente e do painel de comandas. |
| 4.2.2 | Teste piloto na JV em horário de menor movimento | 3 | Alta | com-a-jv, homologação | Usar o sistema com clientes reais em um horário tranquilo, mantendo a caderneta como backup. |
| 4.2.3 | Coletar o feedback das sócias | 1 | Normal | com-a-jv, homologação | Registrar no ClickUp o que funcionou, o que ficou difícil e o que precisa mudar. |
| 4.2.4 | Fazer os ajustes da homologação | 6 | Alta | homologação | Corrigir e melhorar os pontos levantados no teste piloto. |
| 4.2.5 | Aprovação da JV para implantar | 0,5 | Alta | com-a-jv, homologação | Obter o OK das sócias para colocar o sistema em uso no dia a dia. |

## 5. Implantação na JV Conveniência (25 h)

### 5.1 Ambiente de Produção

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 5.1.1 | Hospedar o back-end e o banco de dados | 4 | Alta | implantação | Publicar a API Kotlin/Spring e o banco PostgreSQL em um serviço de hospedagem com plano gratuito ou de baixo custo. |
| 5.1.2 | Publicar o front-end Flutter Web | 2 | Alta | implantação | Gerar o build web do Flutter e publicar o cardápio e o painel em um endereço acessível pela internet. |
| 5.1.3 | Preparar o celular/tablet da área de preparo | 1 | Normal | com-a-jv, implantação | Deixar o painel de comandas salvo na tela inicial do dispositivo, com o login das sócias, e verificar o Wi-Fi do local. |

### 5.2 Preparação da Operação

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 5.2.1 | Gerar os QR Codes das comandas | 1 | Alta | implantação | Gerar um QR Code único para cada número de comanda, apontando para o cardápio já com a comanda identificada. |
| 5.2.2 | Imprimir e plastificar os cartões de comanda | 2 | Normal | implantação | Montar os cartões físicos com o número da comanda e o QR Code, resistentes para uso no balcão e nas mesas. |
| 5.2.3 | Cadastrar o cardápio real no sistema | 2 | Alta | implantação | Cadastrar todos os produtos, categorias e preços atuais da JV Conveniência. |
| 5.2.4 | Criar os usuários das sócias | 0,5 | Normal | implantação | Criar o login de acesso ao painel para cada uma das duas sócias. |

### 5.3 Treinamento e Go-live

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 5.3.1 | Treinar as sócias no uso do painel | 2 | Alta | com-a-jv, implantação | Treinamento prático: ver comandas, marcar entregas, lançar item manual, fechar comanda e cadastrar produtos. |
| 5.3.2 | Criar um guia rápido de uso (1 página) | 2 | Normal | implantação | Passo a passo simples com imagens das telas, para as sócias consultarem no dia a dia. |
| 5.3.3 | Primeiro dia de operação com o sistema (go-live) | 4 | Urgente | com-a-jv, implantação | Equipe presente no local no primeiro dia de uso para tirar dúvidas e resolver problemas na hora. |
| 5.3.4 | Acompanhar as primeiras semanas de uso | 4 | Normal | com-a-jv, implantação | Manter contato com as sócias e registrar no ClickUp os problemas e sugestões que aparecerem. |
| 5.3.5 | Substituir definitivamente a caderneta de papel | 0,5 | Normal | com-a-jv, implantação | Confirmar com as sócias que o sistema atende a operação e deixar de usar a caderneta. |

## 6. Documentação e Encerramento (12 h)

### 6.1 Documentação Técnica

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 6.1.1 | README do repositório | 2 | Normal | documentação | Explicar o projeto, as tecnologias (Flutter, Kotlin + Spring + Maven, PostgreSQL) e o passo a passo para rodar o sistema. |
| 6.1.2 | Documentação da API | 3 | Normal | documentação | Listar os endpoints com método, rota, exemplo de requisição e de resposta. |
| 6.1.3 | Documento de arquitetura e banco de dados | 3 | Normal | documentação | Incluir o diagrama de arquitetura, o DER e a descrição das tabelas. |
| 6.1.4 | Organizar os diagramas no repositório | 1 | Baixa | documentação | Salvar no repositório os diagramas de casos de uso, fluxo de atendimento e protótipos. |

### 6.2 Encerramento do Projeto

| Código | Pacote | Horas | Prioridade | Tags | Descrição |
|---|---|---|---|---|---|
| 6.2.1 | Reunião de encerramento com a JV | 1 | Normal | com-a-jv, gestão | Apresentar o resultado final do projeto e os ganhos em relação à caderneta de papel. |
| 6.2.2 | Termo de aceite do sistema | 1 | Baixa | com-a-jv, gestão | Formalizar com as sócias que o sistema foi entregue e está em uso. |
| 6.2.3 | Registrar as lições aprendidas | 1 | Baixa | gestão | Registrar o que funcionou bem e o que pode melhorar no processo de implantação, para os próximos clientes. |
