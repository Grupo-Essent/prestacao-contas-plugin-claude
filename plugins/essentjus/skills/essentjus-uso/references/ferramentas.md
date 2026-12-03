# Ferramentas do MCP EssentJus

Catálogo publicado na página Acesso à API e ao MCP do EssentJus (conferido em 03/12/2026). O servidor envia a lista atualizada em `tools/list`; se houver diferença, vale a do servidor.

## Gravam dados (exigem pedido explícito do usuário)

| Nome técnico | Finalidade |
| --- | --- |
| confirmar_lancamento | Grava a prévia validada de despesa ou receita (token_confirmacao) |
| anexar_comprovante_lancamento | Anexa PDF, JPEG ou PNG (até 15 MB) a despesa ou receita já criada |
| solicitar_exportacao | Gera XLSX de receitas, despesas, lançamentos ou pessoas |
| confirmar_importacao_planilha | Grava planilha cuja prévia voltou sem erros |

## Consultam dados

| Área | Nome técnico | Finalidade |
| --- | --- | --- |
| Candidaturas | buscar_candidaturas | Localiza candidaturas por nome, documento, ano, cargo, UF ou município |
| Candidaturas | consultar_candidatura | Dados consolidados de uma candidatura |
| Candidaturas | comparar_movimentacoes_candidaturas | Compara de 2 a 5 candidaturas por tipo e fonte |
| Candidaturas | consultar_drd | DRD completo de um candidato no período |
| Cadastros | listar_entidades | Entidades acessíveis (id, nome, CNPJ, CPF, partido, UF) |
| Cadastros | listar_pessoas | Pessoas e fornecedores de uma entidade |
| Lançamentos | consultar_total_lancamentos | Totais de receitas, despesas, saldos e quantidades |
| Lançamentos | listar_despesas | Despesas com fornecedor, documento, itens, parcelas e pagamentos |
| Lançamentos | listar_receitas | Receitas (doações) com doador, parcelas e recebimentos |
| Lançamentos | listar_tipos_despesa_entidade | Tipos ativos de despesa com totais do período |
| Lançamentos | listar_tipos_receita_entidade | Tipos ativos de receita com totais do período |
| Lançamentos | consultar_lancamentos_sem_comprovacao | Lançamentos sem comprovante, com totais e percentuais |
| Lançamentos | consultar_auditoria_lancamentos | Grupos de auditoria (período de até 366 dias) |
| Lançamentos | listar_alertas_pendencias | Pendências abertas da entidade |
| Lançamentos | consultar_instrucoes_lancamento | Passo a passo da tela para cadastrar despesa ou receita |
| Lançamentos | consultar_requisitos_lancamento | O que o tipo exige antes de validar pelo MCP |
| Lançamentos | validar_despesa / validar_receita | Prévia sem gravar; devolve token_confirmacao (15 min, uso único) |
| Lançamentos | editar_despesa / editar_receita | Prévia de alteração de lançamento criado pelo MCP |
| Tesouraria | listar_contas_bancarias | Contas, saldos e contagens |
| Tesouraria | listar_movimentos_tesouraria | Movimentos por conta, período e status de conciliação |
| Tesouraria | listar_lancamentos_extrato | Lançamentos de extrato e vínculo com lançamento |
| Tesouraria | consultar_conciliacao_tesouraria | Visão consolidada da conciliação |
| Tesouraria | consultar_regras_tesouraria | Regras de conta, conciliação e extrato |
| Sistema | consultar_instrucoes_sistema | Uso geral: cadastros, módulos, importações e relatórios |
| Sistema | buscar_rotas_sistema | Onde fica cada tela no menu e a URL |
| Sistema | consultar_base_conhecimento | Base do Assistente Eleitoral, inclusive modelos de nota e diligência |
| Planilhas | obter_modelo_planilha | Modelo XLSX de despesas, receitas ou pessoas |
| Processamentos | consultar_processamento | Status de exportação ou importação |
| Processamentos | listar_processamentos | Processamentos recentes do usuário |

## Limites conhecidos

- `listar_alertas_pendencias` não inclui doador beneficiário, prazo de 72h, limite de gastos, parcelas vencidas nem lançamentos sem comprovação. Esses itens vêm de outras ferramentas.
- `consultar_lancamentos_sem_comprovacao` aponta ausência de anexo; não avalia se o documento anexado é adequado.
- `anexar_comprovante_lancamento` não anexa em lançamento conciliado, auditado ou de período fechado.
- Ferramentas de tesouraria apenas consultam: não conciliam nem alteram valores.
