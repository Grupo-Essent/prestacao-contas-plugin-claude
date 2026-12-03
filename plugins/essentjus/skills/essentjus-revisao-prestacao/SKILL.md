---
name: essentjus-revisao-prestacao
description: Roteiro de revisão da prestação de contas de uma entidade no EssentJus, somente leitura. Use quando o usuário pedir "revise a prestação de contas", "faça um check-up da entidade", "o que falta para fechar a prestação", "levante as pendências do candidato", "relatório de pendências e comprovação", "a conciliação está em dia?".
---

# Revisão da prestação de contas (somente leitura)

Este roteiro levanta o estado de uma entidade num período e entrega um relatório com o que precisa de ação. Não grava nada: não chame ferramentas de gravação durante a revisão, mesmo que encontre algo para corrigir. Siga também as regras da skill `essentjus-uso`.

## Entradas

- **Entidade**: obtenha o `entidade_id` com `listar_entidades`. Havendo mais de uma correspondência, pergunte.
- **Período**: pergunte se não foi dito. Para prestação de contas de campanha, sugira o período da campanha informado pelo usuário. A auditoria aceita no máximo 366 dias por consulta: divida períodos maiores.

## Etapas

Faça as consultas nesta ordem e guarde os números de cada uma:

1. **Totais** – `consultar_total_lancamentos` (receitas, despesas, saldo, quantidades).
2. **Pendências abertas** – `listar_alertas_pendencias`, percorrendo todas as páginas.
3. **Comprovação** – `consultar_lancamentos_sem_comprovacao` (tipo `todos`, `per_page` 50, percorrendo as páginas se o usuário quiser a lista completa). Registre quantidade, valor e percentual sem comprovante de despesas e de receitas.
4. **Auditoria** – `consultar_auditoria_lancamentos` (tipo `ambos`): gasto sem relacionada, despesa ou receita sem comprovação, fonte vedada, doador beneficiário de programa social. Registre quantidade e valor por grupo.
5. **Tesouraria** – `consultar_conciliacao_tesouraria` (status `todos`): resumo por status e por conta; destaque não conciliados e parciais.
6. **Regras de apoio (quando útil)** – para explicar o impacto de um achado, use `consultar_base_conhecimento` e cite o trecho e o documento. Não afirme regra sem fonte.

Se alguma ferramenta falhar, registre a falha no relatório e siga com as demais.

## Conferências

- Compare o grupo "sem comprovação" da auditoria com o diagnóstico de comprovação. Se os números divergirem, mostre os dois e diga que a diferença precisa ser verificada; não escolha um.
- Não trate a primeira página de uma lista como o total.
- Não conclua que um lançamento está irregular só por estar num grupo de auditoria. Descreva como "sinalizado pelo sistema" e indique o que verificar.

## Relatório

Entregue nesta ordem:

1. **Resumo** (3 a 5 linhas): entidade (nome e id), período, situação geral e as três ações mais importantes.
2. **Números do período** (tabela): receitas, despesas, saldo, quantidade de lançamentos.
3. **O que precisa de ação** (tabela): item, quantidade, valor (R$), origem (ferramenta), próxima ação. Inclua pendências abertas, lançamentos sem comprovante, grupos de auditoria com itens e contas com movimentos não conciliados.
4. **Detalhe por grupo**: até 10 lançamentos mais relevantes por valor em cada grupo, com data, pessoa, valor e id; diga quantos ficaram de fora.
5. **Pontos de atenção e limites**: divergências entre fontes, consultas que falharam, o que a revisão não cobre (por exemplo prazo de 72h e limite de gastos não vêm nas pendências).

Valores em reais no formato brasileiro. Datas no formato dd/mm/aaaa no texto.

Ao final, ofereça: anexar comprovantes ou lançar o que estiver faltando (skill `essentjus-lancamento`), gerar a exportação XLSX dos itens (`solicitar_exportacao`, só com pedido explícito) ou transformar o relatório em documento.
