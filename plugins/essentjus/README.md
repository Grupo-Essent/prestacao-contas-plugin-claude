# Plugin EssentJus para o Claude

Instruções para o Claude trabalhar com o EssentJus de forma correta e segura. Funciona no Claude Desktop e no Claude na web.

## O que o plugin faz

| Skill | Quando é usada |
| --- | --- |
| essentjus-uso | Em todo pedido que envolve o EssentJus: identifica a entidade, usa as ferramentas em vez de responder de memória, cita a base de conhecimento, nunca grava sem prévia e confirmação, protege o token |
| essentjus-configurar | Para conectar, testar e resolver problemas (401, entidade não encontrada, respostas cortadas, ferramentas ausentes) |
| essentjus-revisao-prestacao | Revisão somente leitura de uma entidade: totais, pendências, comprovação, auditoria e conciliação, com relatório |
| essentjus-lancamento | Lançar ou corrigir despesa e receita com prévia, confirmação explícita e anexo de comprovante |
| essentjus-automacao | Identifica tarefas repetitivas e cria scripts locais (Python ou shell) que processam exportações e planilhas sem gastar tokens; nunca acessam o EssentJus nem usam o token |
| essentjus-melhoria | Quando o MCP não resolve um pedido, prepara o texto do chamado de melhoria para a equipe de desenvolvimento |

## Como o plugin trabalha

- O Claude resolve tudo pelo MCP do EssentJus. Não abre navegador nem controla a tela para fazer o que o MCP não faz, a não ser que você peça explicitamente depois de ser avisado.
- Quando um pedido não é possível pelo MCP, o Claude explica o limite, indica onde fazer na tela e sugere um chamado de melhoria.
- Tarefas repetitivas com arquivos (exportações, planilhas, relatórios) podem virar script local, criado com sua autorização, para economizar tokens. Scripts não acessam o EssentJus nem usam o token.
- Melhorias que tocam o EssentJus não são feitas no computador de ninguém. O chamado vai para a equipe de desenvolvimento pelo sistema de chamados; a equipe altera o repositório do plugin e publica uma nova versão para todos.

## Instalação (cada colaborador, uma vez)

1. **Instale o plugin**: no Claude Desktop, abra **Plugins** na barra lateral > **Adicionar** > **Adicionar marketplace** > **Adicionar de um repositório**, informe `Grupo-Essent/prestacao-contas-plugin-claude`, clique em **Sincronizar** e, na página do **Essentjus**, clique em **Adicionar**. O plugin funciona no Cowork e no Claude Code; não é usado no Chat.
2. **Conecte o EssentJus (primeiro uso)**: numa tarefa nova do Cowork, peça "teste a conexão com o EssentJus". O Claude mostra um comando para o Terminal (Mac) ou o Prompt de Comando (Windows). O comando pede o **Token plugin claude** (copiado na sua página de usuário do EssentJus), confere com o servidor, guarda o token no cofre do sistema e registra o EssentJus no Claude Desktop. Depois, feche o Claude por completo e abra de novo.
3. **Teste**: peça de novo "teste a conexão com o EssentJus".

O plugin não contém token nem senha. Cada pessoa usa o próprio token, que fica nas Chaves do macOS ou protegido pelo Windows (DPAPI), só no seu computador. Para trocar o token, rode o comando de novo.

## Segurança

- Nunca cole o token no chat, em e-mail, print ou planilha. Se vazar, gere um novo token no EssentJus (o anterior para de valer) e rode o comando de conexão de novo.
- O Claude só grava lançamentos depois de mostrar a prévia e receber sua confirmação.

## Versões

| Versão | Data | Mudanças |
| --- | --- | --- |
| 0.4.0 | 07/12/2026 | Conexão pelo comando no Terminal/Prompt de Comando, que pede o token e guarda no cofre do sistema; sem formulário de conector |
| 0.3.5 | 04/12/2026 | Instruções de instalação e atualização conforme a tela atual do Claude Desktop (Verificar atualizações + Atualizar) |
| 0.3.4 | 03/12/2026 | Token do plugin = Token plugin claude da página de usuário |
| 0.3.3 | 03/12/2026 | Instalação e atualização pelo marketplace público do repositório |
| 0.3.2 | 03/12/2026 | Link do sistema de chamados (desk.auvo.com.br) na skill de melhoria; distribuição por arquivo .plugin de cada release |
| 0.3.1 | 03/12/2026 | Referência ao repositório oficial do plugin |
| 0.3.0 | 03/12/2026 | Skill de automação local para economizar tokens (só arquivos, sem API e sem token); orientação de exportar em vez de paginar |
| 0.2.0 | 03/12/2026 | MCP como canal preferencial, sem navegador por conta própria; skill de solicitação de melhoria; proibição de ajustes locais |
| 0.1.0 | 03/12/2026 | Primeira versão: uso, configuração, revisão da prestação de contas e lançamento |

Servidor MCP: https://app.essentjus.com.br/mcp (35 ferramentas em 03/12/2026).

## Atualizações

Quando a equipe anunciar uma versão nova, abra **Plugins**, use **Verificar atualizações** no menu do marketplace `prestacao-contas-plugin-claude` e clique em **Atualizar** na página do Essentjus. O código oficial fica no repositório Grupo-Essent/prestacao-contas-plugin-claude. Não altere os arquivos do plugin no seu computador: mudanças locais se perdem na próxima atualização e deixam o comportamento diferente do restante da equipe.
