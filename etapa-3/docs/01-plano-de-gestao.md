# Plano de gestão do projeto

Complementa as tarefas 1.2.4 (cronograma), 1.2.5 (riscos) e 1.2.6 (comunicação) da EAP.

## Recursos e papéis

| Papel | Responsabilidade | Foco | Horas | Pacotes | Integrante |
|---|---|---|---|---|---|
| R1 | Gestão do projeto e relação com a JV | Kickoff, agenda com a JV, reuniões semanais, riscos, homologação, go-live e encerramento | 42,5 | 1.1.1, 1.1.2, 1.1.3, 1.1.4, 1.2.1, 1.2.2, 1.2.3, 1.2.4, 1.2.5, 1.2.6, 1.3.1, 1.3.2, 1.3.3, 1.3.4, 2.1.1, 2.1.2, 2.1.6, 4.2.1, 4.2.3, 4.2.5, 5.3.3, 5.3.4, 5.3.5, 6.2.1, 6.2.2, 6.2.3 | _a definir (1.1.3)_ |
| R2 | Back-end e banco de dados | Arquitetura, banco PostgreSQL, API Kotlin + Spring e login | 45 | 2.2.4, 3.1.1, 3.1.2, 3.2.1, 3.2.2, 3.2.3, 3.2.4, 3.2.5, 3.2.6, 3.2.7, 3.2.8 | _a definir (1.1.3)_ |
| R3 | Front-end do cliente e implantação | Cardápio Flutter do cliente, hospedagem, QR Codes e preparação da operação | 41,5 | 2.1.3, 2.2.2, 2.3.1, 3.3.1, 3.3.2, 3.3.3, 3.3.4, 5.1.1, 5.1.2, 5.1.3, 5.2.1, 5.2.2, 5.2.3, 5.2.4 | _a definir (1.1.3)_ |
| R4 | Front-end da atendente e protótipos | Protótipos e telas do painel da atendente, ajustes da homologação e treinamento | 46 | 2.3.2, 2.3.3, 3.4.1, 3.4.2, 3.4.3, 3.4.4, 3.4.5, 3.4.6, 4.2.4, 5.3.1 | _a definir (1.1.3)_ |
| R5 | Qualidade, modelagem e documentação | Requisitos, casos de uso, DER, testes, guia rápido e documentação técnica | 44 | 2.1.4, 2.1.5, 2.2.1, 2.2.3, 4.1.1, 4.1.2, 4.1.3, 4.1.4, 4.1.5, 4.2.2, 5.3.2, 6.1.1, 6.1.2, 6.1.3, 6.1.4 | _a definir (1.1.3)_ |

Recursos materiais: ClickUp (plano gratuito), repositório Git, hospedagem de baixo custo, celular ou tablet da área de preparo e cartões plastificados com QR Code.

## Cronograma (semanas relativas)

| Entrega | Início | Fim |
|---|---|---|
| 1.1 Iniciação | S1 | S1 |
| 1.2 Planejamento | S1 | S2 |
| 1.3 Monitoramento e Controle | S1 | S13 |
| 2.1 Levantamento de Requisitos | S1 | S2 |
| 2.2 Modelagem do Sistema | S2 | S3 |
| 2.3 Protótipos de Tela | S3 | S3 |
| 3.1 Banco de Dados (PostgreSQL) | S4 | S4 |
| 3.2 Back-end (Kotlin + Spring + Maven) | S4 | S8 |
| 3.3 Front-end Cliente - Cardápio Digital (Flutter) | S4 | S8 |
| 3.4 Front-end Atendente - Painel de Comandas (Flutter) | S4 | S8 |
| 4.1 Testes do Sistema | S8 | S9 |
| 4.2 Homologação com a JV | S9 | S10 |
| 5.1 Ambiente de Produção | S10 | S10 |
| 5.2 Preparação da Operação | S10 | S10 |
| 5.3 Treinamento e Go-live | S11 | S13 |
| 6.1 Documentação Técnica | S9 | S12 |
| 6.2 Encerramento do Projeto | S13 | S13 |

### Marcos

| Marco | Semana | Descrição | Tarefa que fecha |
|---|---|---|---|
| M1 | S3 | Protótipos validados com a JV | 2.3.3 |
| M2 | S9 | Sistema testado pela equipe | 4.1.5 |
| M3 | S10 | Aprovação da JV para implantar | 4.2.5 |
| M4 | S11 | Go-live na JV | 5.3.3 |
| M5 | S13 | Termo de aceite e encerramento | 6.2.2 |

## Registro de riscos

| ID | Risco | Probabilidade | Impacto | Resposta | Dono |
|---|---|---|---|---|---|
| R01 | Atraso no desenvolvimento pela carga das outras disciplinas | Alta | Alto | Priorizar o fluxo urgente (pedido → entrega → fechamento), folga nas semanas 11 a 13 e reunião semanal | R1 |
| R02 | Falta de continuidade após o semestre (hospedagem e suporte) | Alta | Alto | Acordo de continuidade assinado antes do go-live, documentação completa e hospedagem de baixo custo definida | R1 |
| R03 | Internet instável no local durante o pico | Média | Alto | Testar Wi-Fi e 4G (5.1.3), painel leve e caderneta como contingência nas primeiras semanas | R3 |
| R04 | Resistência à troca da caderneta | Média | Alto | Sócia valida protótipos, piloto em horário calmo, treinamento e guia de uma página | R4 |
| R05 | Pedido em comanda alheia (link do QR alterado ou cartão reutilizado) | Média | Alto | Código aleatório no QR e conta aberta pela atendente ao entregar o cartão (melhoria M05) | R2 |
| R06 | Sócia sem tempo para reuniões e validações | Média | Médio | Agenda das 20 tarefas com-a-jv combinada no kickoff, em horários de menor movimento | R1 |
| R07 | Cliente sem celular, sem bateria ou sem leitor de QR | Média | Médio | Lançamento manual pela atendente (3.4.4) sempre disponível | R4 |
| R08 | Erro no cálculo do fechamento | Baixa | Alto | Teste CT05 com 10 comandas e caderneta em paralelo no piloto | R5 |
| R09 | Saída ou ausência de um integrante | Média | Médio | Pares por área e documentação no repositório | R1 |
| R10 | Limites do plano gratuito do ClickUp (Gantt, anexos) | Baixa | Baixo | Gantt só nos marcos e arquivos pesados no repositório | R5 |

## Plano de comunicação

| O quê | Para quem | Quando | Como | Responsável |
|---|---|---|---|---|
| Reunião de acompanhamento da equipe | Equipe | Semanal, 30 min, online | Quadro do ClickUp filtrado por status e At Risk | R1 |
| Atualização de status das tarefas | Equipe e professor | Sempre que uma tarefa mudar | ClickUp (status, comentários e tempo) | Cada integrante |
| Avisos e agendamentos com a JV | Sócia | Quando necessário | Grupo de WhatsApp da equipe com a sócia | R1 |
| Validações com a JV (tarefas com-a-jv) | Sócia | Nos marcos M1, M3, M4 e M5 | Visita presencial em horário de menor movimento | R1 |
| Registro de feedback da sócia | Equipe | Até 1 dia após o contato | Comentário na tarefa do ClickUp (1.3.3) | R1 |
| Acompanhamento pelo professor | Professor | Encontros avaliativos | Workspace da disciplina e relatórios | R1 |
| Encerramento | Sócia e professor | Semana 13 | Reunião final e termo de aceite (6.2) | R1 |
