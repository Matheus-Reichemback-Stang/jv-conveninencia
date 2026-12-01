# Testes

## Testes de verificação da EAP (executados)

Aplicados sobre os dados do ClickUp em 30/11/2026, sem alterar o espaço.

| ID | Verificação | Resultado | Situação |
|---|---|---|---|
| V01 | Soma das estimativas igual ao total apresentado na Etapa 2 | 219 h no ClickUp = 219 h nos slides | Aprovado |
| V02 | Estrutura com 6 fases, 17 entregas e 76 pacotes | 6 pastas, 17 listas e 76 tarefas | Aprovado |
| V03 | Todo pacote entre 0,5 h e 8 h (limite adotado pela equipe) | Mínimo 0,5 h e máximo 8 h | Aprovado |
| V04 | Todo pacote com descrição do entregável (dicionário da EAP) | 76 de 76 com descrição | Aprovado |
| V05 | Todo pacote com prioridade e tag de área | 76 de 76 | Aprovado |
| V06 | Código da EAP coerente com a fase e a entrega | 76 de 76 (ex.: 3.2.5 está na lista 3.2) | Aprovado |
| V07 | Tarefas que dependem da JV identificadas | 20 tarefas com a tag com-a-jv | Aprovado |
| V08 | Todo requisito do escopo ligado a pelo menos um pacote | 16 de 17 requisitos (ver Seção 4.2) | Parcial |
| V09 | Pacotes com responsável definido | 0 de 76 | Reprovado |
| V10 | Pacotes com data de início ou de entrega | 0 de 76 | Reprovado |
| V11 | Dependências entre pacotes cadastradas | Nenhuma dependência | Reprovado |
| V12 | Status coerente com o que já foi feito | 30/11: 1.2.1, 1.2.2 e 1.2.3 feitas na Etapa 2, mas em To Do. 01/12: status corrigido (M02) e reteste aprovado | Aprovado |
| V13 | Marcos (milestones) do projeto definidos | Nenhum marco cadastrado | Reprovado |

Resultado: na primeira rodada (30/11) foram 7 aprovados, 1 parcial e 5 reprovados. Em 01/12 a equipe aplicou a melhoria M02 (status atualizado: 40 Complete, 11 In Progress, 6 Planning e 19 To Do) e refez a V12, que passou. Resultado atual: 8 aprovados, 1 parcial e 4 reprovados, todos no controle da execução (responsáveis, datas, dependências e marcos).

## Plano de testes de aceitação do sistema (a executar)

| ID | Caso de teste | Requisitos | Tarefa da EAP | Critério de aceite | Situação |
|---|---|---|---|---|---|
| CT01 | Ler o QR Code do cartão abre o cardápio da comanda certa | RF01, RF02 | 4.1.3 | Abre em até 3 s, com o número correto | Não executado |
| CT02 | Pedido feito sem cadastro aparece no painel | RF03, RF04 | 4.1.3 | Aparece em até 5 s | Não executado |
| CT03 | Marcar item como entregue atualiza o status | RF05 | 4.1.3 | Status muda nas duas telas | Não executado |
| CT04 | Lançar item manual na comanda | RF06 | 4.1.3 | Concluído em até 30 s | Não executado |
| CT05 | Total do fechamento confere com a soma dos itens | RF07 | 4.1.3 | Diferença zero em 10 comandas | Não executado |
| CT06 | QR de comanda encerrada não lança pedido na conta seguinte | RF08 | 4.1.3 | Pedido bloqueado | Não executado |
| CT07 | Painel não abre sem login | RF09, RNF04 | 4.1.1 | Acesso negado | Não executado |
| CT08 | Produto cadastrado aparece no cardápio | RF10 | 4.1.1 | Visível na próxima leitura | Não executado |
| CT09 | Cardápio funciona em Android e iPhone sem instalar app | RNF01, RNF02 | 4.1.2 | Fluxo completo nos dois | Não executado |
| CT10 | Pico simulado: 10 comandas e 30 pedidos em 10 min | RNF03 | 4.1.4 | Sem erro, resposta até 2 s | Não executado |
| CT11 | Queda de internet durante o atendimento | RNF05 | 4.2.2 | Contingência aplicada sem perder pedidos | Não executado |
| CT12 | Piloto na JV em horário de menor movimento | Todos | 4.2.2 | Aprovação da sócia (4.2.5) | Não executado |
| CT13 | Cancelar item lançado por engano | M10 | 4.1.3 | Item sai do total e o cancelamento fica registrado | Não executado |

## Testes funcionais do ClickUp (executados)

| ID | O que foi testado | Resultado | Situação |
|---|---|---|---|
| TF01 | Filtrar o que depende da sócia (tag com-a-jv) | 20 tarefas, de 1.1.1 a 6.2.2, nas 6 fases | Aprovado |
| TF02 | Filtrar o que é da implantação (tag implantação) | 12 tarefas, todas da fase 5 | Aprovado |
| TF03 | Buscar um tema na EAP (“QR Code”) | 11 tarefas em 4 fases, do kickoff ao teste do fluxo | Aprovado |
| TF04 | Abrir um pacote e ler o que ele pede (5.3.3 Go-live) | Descrição, 4 h, prioridade urgente e 2 tags | Aprovado |
| TF05 | Status disponíveis para acompanhar a execução | 8 status, incluindo at risk e update required | Aprovado |
| TF06 | Navegar pela hierarquia da EAP | 6 pastas e 17 listas, na ordem da EAP | Aprovado |
| TF07 | Saber quem faz cada tarefa e quando | Nenhum responsável ou data em 76 tarefas | Reprovado |
| TF08 | Comparar horas estimadas e gastas | Tempo gasto zerado em todas as tarefas | Reprovado |

## Teste de cenário: uma sexta-feira à noite (executado)

| Hora | Situação | Requisito · teste | Resultado | Observação |
|---|---|---|---|---|
| 21h00 | Cliente chega e recebe o cartão 07 | RF01 · CT01 | Coberto | Conta precisa ser aberta pela atendente (M05) |
| 21h02 | Lê o QR Code e abre o cardápio | RF02 · CT01 | Coberto | — |
| 21h05 | Pede 2 copões e 1 espetinho sem cadastro | RF03 · CT02 | Coberto | — |
| 21h05 | Pedido aparece no painel da sócia | RF04 · CT02 | Coberto | — |
| 21h15 | Sócia entrega e marca como entregue | RF05 · CT03 | Coberto | — |
| 21h30 | Amigo sem celular pede no balcão | RF06 · CT04 | Coberto | Lançamento manual |
| 21h40 | Espetinho acaba; produto sai do cardápio | RF10 · CT08 | Coberto | Desativar produto (3.2.3) |
| 21h45 | Cliente pediu errado e quer cancelar um item | — | Lacuna | Nenhum requisito ou pacote prevê cancelar item |
| 22h10 | Internet cai por 10 minutos | RNF05 · CT11 | Lacuna | Sem plano de contingência na EAP |
| 23h30 | Grupo quer dividir a conta | — | Parcial | Fora do escopo; total por comanda resolve em parte |
| 23h40 | Fechamento com total automático | RF07 · CT05 | Coberto | Pagamento segue fora do sistema |
| 23h45 | Cliente vai embora levando o cartão | — | Lacuna | Sem procedimento para cartão perdido |

Resultado: 8 cobertos, 1 parcial e 3 lacunas (cancelar item, queda de internet e cartão perdido). Viraram as melhorias M10 a M12 e o caso de teste CT13.
