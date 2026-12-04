---
name: essentjus-melhoria
description: Prepara uma solicitação de melhoria do plugin ou do MCP do EssentJus para a equipe de desenvolvimento, a ser registrada no sistema de chamados. Use quando um pedido não puder ser atendido pelo MCP do EssentJus, quando uma ferramenta faltar ou se comportar mal, ou quando o usuário disser "isso deveria funcionar", "sugira uma melhoria", "abra um chamado para o plugin", "peça à equipe para incluir".
---

# Solicitação de melhoria do plugin EssentJus

O plugin evolui por atualizações oficiais. A equipe de desenvolvimento recebe as solicitações pelo sistema de chamados (https://desk.auvo.com.br/), faz a mudança no repositório do plugin (Grupo-Essent/prestacao-contas-plugin-claude) e distribui uma nova versão a todos os colaboradores. Nenhuma melhoria é feita localmente.

## Quando sugerir

- O MCP não tem ferramenta ou parâmetro para o pedido.
- Uma ferramenta devolve erro, dado incompleto ou comportamento diferente do descrito.
- As instruções do plugin levaram a um resultado errado ou a uma pergunta desnecessária.
- O usuário precisou fazer na tela algo que seria útil pelo Claude.
- Uma automação local (skill `essentjus-automacao`) se mostrou útil para outros colaboradores ou só funcionaria com acesso direto ao EssentJus. Anexe o script ao chamado como proposta.

Sugira em uma frase ao final da resposta: "Isso não está disponível pelo MCP. Quer que eu prepare o texto do chamado de melhoria para a equipe de desenvolvimento?" Não insista se o usuário recusar.

## O que não fazer

- Não edite os arquivos do plugin, não crie scripts que acessem o EssentJus, servidores MCP alternativos nem automações de navegador como solução definitiva. Scripts locais que só processam arquivos seguem a skill `essentjus-automacao`.
- Não registre o chamado por conta própria em sistema externo. Entregue o texto para o colaborador registrar.
- Não inclua token, senha, CPF, dados bancários ou valores de pessoas no chamado. Use ids de entidade e de lançamento quando forem necessários para reproduzir.

## Texto do chamado

Monte o chamado em um bloco único, pronto para copiar, com estes campos:

```
Título: [Plugin EssentJus] <o que falta, em até 10 palavras>
Tipo: nova função | correção | ajuste nas instruções | script/ferramenta
Pedido do usuário: <o que o colaborador queria fazer, em 1 a 3 linhas>
O que foi tentado: <ferramentas do MCP chamadas e o resultado ou erro de cada uma>
O que falta: <ferramenta, parâmetro ou regra que resolveria; se for hipótese, diga que é hipótese>
Impacto: <com que frequência acontece, quantas pessoas ou entidades afeta, que trabalho manual exige hoje>
Exemplo para reproduzir: <entidade_id, período, ids de lançamento, sem dados pessoais>
Prioridade sugerida: alta | média | baixa (justifique em uma linha)
Versão do plugin: <versão em plugin.json, se conhecida>
Data: <data de hoje>
```

Depois do bloco, diga ao colaborador para registrar o chamado no sistema de chamados da equipe de desenvolvimento, em https://desk.auvo.com.br/ (login com o próprio usuário), colando o texto e, se houver urgência, avisar o responsável. Não abra o navegador para registrar o chamado: quem registra é o colaborador.

## Depois da atualização

Quando a equipe aprova a mudança no repositório, publica uma nova versão e avisa os colaboradores. O colaborador atualiza em **Plugins**: **Verificar atualizações** no menu do marketplace `prestacao-contas-plugin-claude` e, na página do Essentjus, **Atualizar**. As regras novas passam a valer em tarefas novas.
