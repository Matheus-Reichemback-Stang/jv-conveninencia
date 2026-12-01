# Requisitos e rastreabilidade

Status em 30/11/2026. **Planejamento** indica se a EAP contempla o requisito; a implantação ainda não começou, então nenhum requisito está em uso na JV.

| ID | Requisito | Origem | Pacotes da EAP | Planejamento | Observação |
|---|---|---|---|---|---|
| RF01 | Cartão físico com número e QR Code único por comanda | Escopo | 5.2.1, 5.2.2 | Completo | — |
| RF02 | QR Code abre o cardápio com a comanda já identificada | Escopo | 3.3.2, 3.2.3 | Completo | Ver melhoria M05 (segurança do link). |
| RF03 | Cliente escolhe itens, vê o carrinho e confirma sem cadastro | Escopo | 3.3.3, 3.2.4 | Completo | — |
| RF04 | Visão de Comandas Abertas com os valores | Escopo | 3.4.2, 3.2.5 | Completo | — |
| RF05 | Detalhes da comanda e marcação de item entregue | Escopo | 3.4.3, 3.2.6 | Completo | — |
| RF06 | Lançamento manual rápido pelo atendente | Escopo | 3.4.4, 3.2.5 | Completo | — |
| RF07 | Fechamento com soma automática do total | Escopo | 3.4.5, 3.2.7 | Completo | — |
| RF08 | Encerrar a comanda e liberar o cartão para o próximo cliente | Escopo | 3.2.7 | Parcial | Falta regra que impeça o cliente anterior de pedir pelo mesmo QR. |
| RF09 | Login das atendentes para acessar o painel | EAP | 3.2.8, 3.4.1, 5.2.4 | Completo | — |
| RF10 | Cadastro de produtos, categorias e preços | EAP | 3.2.3, 3.4.6, 5.2.3 | Completo | — |
| RF11 | Cliente consulta os próprios pedidos (“Meus pedidos”) | EAP | 3.3.4 | Completo | Prioridade baixa. |
| RNF01 | Funcionar no navegador, sem instalar aplicativo | Escopo | 3.3.1, 5.1.2 | Completo | — |
| RNF02 | Uso simples por 2 pessoas, em celular ou tablet | Escopo | 2.3.1–2.3.3, 4.1.2, 5.3.1 | Completo | — |
| RNF03 | Resposta rápida no horário de pico | EAP (2.1.5) | 4.1.4 | Parcial | Há teste, mas sem meta numérica. |
| RNF04 | Painel protegido e sem coleta de dados pessoais do cliente | EAP (2.1.5) | 3.2.8 | Parcial | LGPD e minimização de dados não documentadas. |
| RNF05 | Operação continua se a internet cair | Risco (1.2.5) | — | Não atendido | Não há pacote de contingência. |
| RNF06 | Eliminar a caderneta de papel | Escopo | 5.3.5 | Completo | — |

**Síntese:** 13 completos, 3 parciais e 1 não atendido no planejamento.

## Objetivos específicos e entregas essenciais

| Item | Descrição | Status | Evidência |
|---|---|---|---|
| Objetivo 1 | Compreender e aplicar práticas de gestão de projetos no contexto da implantação de sistemas | Parcial | Práticas aplicadas no planejamento (escopo, EAP, estimativas, prioridades, ferramenta). Na execução, já há uma versão inicial do sistema, mas a implantação na JV ainda não começou. |
| Objetivo 2 | Elaborar a EAP para implantação de sistemas | Completo | EAP com 6 fases, 17 entregas e 76 pacotes no ClickUp, verificada na Seção 2.2. |
| Objetivo 3 | Documentar e monitorar a gestão de prazos, recursos e riscos | Parcial | Documentado neste relatório (Seção 5). O monitoramento depende do início da execução. |
| Entrega 1 | Estrutura Analítica de Projeto (EAP) para implantação de sistemas | Completo | Entregue na Etapa 2 e validada nesta etapa. |
| Entrega 2 | Plano de gestão do projeto (cronograma, recursos, riscos e comunicação) | Completo | Entregue neste relatório (Seção 5). Antes existia apenas como tarefas 1.2.4 a 1.2.6. |
| Entrega 3 | Relatório de boas práticas em gestão de projetos de software | Completo | Entregue neste relatório (Seção 2.4). |
