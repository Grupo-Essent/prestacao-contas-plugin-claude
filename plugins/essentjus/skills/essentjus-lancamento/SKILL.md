---
name: essentjus-lancamento
description: Roteiro para lançar ou corrigir despesa ou receita (doação) no EssentJus pelo MCP, com prévia, confirmação explícita e anexo de comprovante. Use quando o usuário pedir "lance uma despesa", "registre esta nota fiscal", "cadastre uma doação", "lance esta receita", "corrija a despesa que você lançou", "anexe o comprovante".
---

# Lançar despesa ou receita no EssentJus

Gravar no EssentJus afeta a prestação de contas de uma entidade. O fluxo tem sempre duas etapas: prévia (não grava) e confirmação (grava). Nunca pule a prévia e nunca grave sem confirmação explícita do usuário nesta conversa. Siga também a skill `essentjus-uso`.

## 1. Reunir o básico

1. **Entidade**: `listar_entidades` → `entidade_id`. Confirme o nome com o usuário se houver dúvida.
2. **Tipo**: `listar_tipos_despesa_entidade` ou `listar_tipos_receita_entidade` → mostre os tipos ativos e confirme qual usar.
3. **Requisitos**: `consultar_requisitos_lancamento` com `entidade_id`, `tipo` e o id do tipo.
   - Se `suportado_mcp` for falso, pare. Explique o motivo devolvido e oriente o cadastro pela tela, usando `consultar_instrucoes_lancamento` para o passo a passo.
   - Use `valores_aceitos` (formas de pagamento, espécies de documento, fontes de recurso, meios de recebimento) e as contas bancárias ativas devolvidas. Não use ids que não vieram daqui.
4. **Dados do documento**: peça ao usuário só o que falta para os campos obrigatórios e condicionais exigidos neste tipo. Se o usuário enviou nota, recibo ou planilha, extraia os dados, mas mostre o que extraiu e confirme antes da prévia. Nunca chute um valor ausente.

Regras que o servidor cobra:
- Cada conta bancária devolvida tem uma `fonte_recurso`. No pagamento ou recebimento, use a fonte da conta escolhida; conta de Fundo Partidário não paga com fonte "outros" e vice-versa.
- Espécie de documento com `exige_documento_descricao` verdadeiro exige `documento_descricao`.
- Fornecedor pessoa jurídica em tipo que exige profissional vinculado (advogado, contador) não é suportado pelo MCP: oriente o cadastro pela tela.

Pontos que costumam faltar:
- Despesa: data, fornecedor (`pessoa_id` existente via `listar_pessoas`, ou `pessoa` nova com CPF/CNPJ, nome e tipo), espécie e número do documento (número não pode ser zero), itens (descrição, quantidade, valor total) e, se à vista, pagamento (conta, forma, fonte de recurso, data, valor, número do documento, exceto em espécie). Se a prazo, parcelas cuja soma feche com os itens.
- Receita: data, valor, doador (quando o tipo exige), fonte de recurso (quando exigida), recebimento (meio, conta, data, valor igual ao da receita, número do documento). Candidato não aceita receita a prazo.

## 2. Prévia

1. Gere uma `chave_externa` única e estável para este lançamento, no formato `claude-<entidade_id>-<aaaammdd>-<documento ou descrição curta>-<hhmmss>`. Sem ela a prévia não devolve token. Reutilize a mesma chave se refizer a prévia do mesmo lançamento (ela evita duplicidade).
2. Chame `validar_despesa` ou `validar_receita`.
3. Se vier `needs_input` ou erros por campo, explique em linguagem simples o que falta e peça ao usuário. Não corrija por conta própria campos de valor, data, pessoa ou conta.
4. Se a prévia for válida, mostre ao usuário uma tabela com: entidade, tipo, data, pessoa (nome e CPF/CNPJ), documento, itens ou descrição, valor total, forma de pagamento ou recebimento, conta, fonte de recurso, à vista ou parcelas, e o `resumo` devolvido. Avise que a prévia vale 15 minutos.
5. Pergunte de forma direta: "Confirma a gravação deste lançamento?" e aguarde.

## 3. Confirmação

- Só com resposta afirmativa explícita ("sim, confirmo", "pode gravar") chame `confirmar_lancamento` com o `token_confirmacao`. Não envie os dados de novo.
- Se o usuário pedir ajuste, refaça a prévia com os dados corrigidos e a mesma `chave_externa`, e peça nova confirmação.
- Token vencido, já usado ou recusado: gere nova prévia; não tente reaproveitar.
- Depois de gravar, informe: status (criado, existente ou atualizado), id do lançamento, `comprovantes_pendentes` e o `link_web` para abrir na tela.
- Status "existente" significa que a mesma `chave_externa` já tinha sido gravada: diga isso e não grave de novo.

## 4. Comprovante

- `anexar_comprovante_lancamento` aceita PDF, JPEG ou PNG de até 15 MB, por `url` HTTPS pública ou `arquivo_token`. Anexa direto, sem prévia; ainda assim, confirme com o usuário qual arquivo vai em qual lançamento antes de chamar.
- Arquivo que está no computador do usuário ou anexado na conversa: não use caminho local nem `file://`, e não gere `arquivo_token` (exigiria o token de API do usuário). Oriente anexar pela tela, usando o `link_web` do lançamento, ou peça um link HTTPS público do arquivo.
- `alvo` pode ser `lancamento` (padrão), `pagamento` (despesa) ou `recebimento` (receita); com várias parcelas, informe `parcela_id`.
- Não é possível anexar em lançamento conciliado, auditado ou de período fechado.

## 5. Corrigir um lançamento

- `editar_despesa` e `editar_receita` só alteram lançamentos criados pelo MCP (origem_api mcp). Localize pelo id ou pela `chave_externa`.
- Os campos enviados substituem os gravados (itens, pagamento, parcelas, pessoa, documento). Mostre o antes e o depois na prévia.
- Siga o mesmo ciclo: prévia, confirmação explícita, `confirmar_lancamento`.
- Lançamento criado pela tela: oriente corrigir pela tela (`link_web` ou `buscar_rotas_sistema`).

## Lotes

Para muitos lançamentos, prefira a importação por planilha: `obter_modelo_planilha`, preenchimento, prévia sem erros e `confirmar_importacao_planilha` com pedido explícito. Se o usuário quiser lançar um a um pelo MCP, faça uma prévia e uma confirmação por lançamento; não agrupe várias gravações numa confirmação só sem listar cada uma.
