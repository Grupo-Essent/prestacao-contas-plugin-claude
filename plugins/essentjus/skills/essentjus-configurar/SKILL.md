---
name: essentjus-configurar
description: Configura e diagnostica a conexão do Claude com o EssentJus. Use quando o usuário pedir para "configurar o EssentJus", "conectar o EssentJus", "instalar o MCP do EssentJus", "testar a conexão", quando as ferramentas do EssentJus não estiverem disponíveis, ou quando aparecer erro 401, "Entidade não encontrada", resposta cortada, "items compressed" ou ferramenta que não responde.
---

# EssentJus: configurar e diagnosticar a conexão

A conexão com o EssentJus é um conector personalizado da conta Claude de cada pessoa, autenticado com o token de API pessoal dela. Este plugin traz as instruções; a conexão é configurada uma vez por usuário e vale no Claude Desktop e no Claude na web.

Regra fixa: nunca peça, leia, digite ou repita o token. Quem cola o token no formulário é o próprio usuário. Se ele colar o token no chat, avise que ficou exposto e oriente gerar um novo.

## 1. Verificar se já está conectado

1. Procure ferramentas do EssentJus nesta conversa (por exemplo `listar_entidades`, `consultar_base_conhecimento`; podem ter prefixo do conector). Se houver busca de ferramentas, procure por "essentjus listar_entidades".
2. Se existirem, faça o teste da seção 3.
3. Se não existirem, pergunte se o conector já foi adicionado:
   - Não foi adicionado: siga a seção 2.
   - Foi adicionado: oriente ativar o conector `essentjus` no menu de ferramentas da conversa (botão de ferramentas/conectores da caixa de mensagem) e abrir uma conversa nova. Se continuar ausente, oriente fechar o Claude Desktop por completo (Cmd+Q no Mac, sair pela bandeja no Windows) e abrir de novo.

## 2. Adicionar o conector (passo a passo para o usuário)

Apresente estes passos numerados, um bloco só:

1. No EssentJus, logado com o próprio usuário, clique no seu nome no canto superior direito para abrir a sua página de usuário (endereço `https://app.essentjus.com.br/usuarios/<ID do usuário>`). Clique em **Copiar** ao lado de **Token plugin claude**. Não use o **Token de Integração**. Avise que essa página mostra o token por inteiro: não compartilhar a tela nem tirar print dela.
2. Abra o link de adição já preenchido: https://claude.ai/customize/connectors?modal=add-custom-connector&connectorName=essentjus&connectorUrl=https%3A%2F%2Fapp.essentjus.com.br%2Fmcp (ou, na mesma página do EssentJus, aba **Claude (app)**, botão **Abrir conectores do Claude**).
3. Confira o nome `essentjus` e a URL `https://app.essentjus.com.br/mcp`.
4. Em **Authentication**, marque **No sign-in**. Não use "Sign in now" nem "Sign in when needed".
5. Em **Request headers**, clique em **Add header**: chave `authorization`; valor `Bearer ` (com espaço) seguido do token colado. Marque **Required**. Clique em adicionar.
6. Abra uma conversa nova, ative o `essentjus` no menu de ferramentas, se não vier ativo, e peça "teste a conexão com o EssentJus".

Cada pessoa usa o próprio token. Nunca use o token de outro colaborador.

## 3. Testar

1. Chame `consultar_base_conhecimento` com a pergunta "Para que serve a nota explicativa na prestação de contas?". Sucesso: volta trecho com `document_title`.
2. Chame `listar_entidades` sem parâmetros. Sucesso: volta lista paginada com as entidades do usuário. Informe quantas entidades o usuário acessa (campo de total da paginação).
3. Informe o resultado em uma linha por teste. Se ambos passarem, diga que está pronto e sugira dois pedidos de exemplo.

## 4. Diagnóstico

| Sintoma | Causa provável | Orientação |
| --- | --- | --- |
| Ferramentas do EssentJus ausentes | Conector não adicionado ou desativado na conversa | Seção 2, ou ativar no menu de ferramentas e abrir conversa nova |
| Erro 401 ou "não autorizado" | Token errado (por exemplo, o Token de Integração no lugar do Token plugin claude), sem "Bearer ", expirado, renovado ou usuário inativo | Copiar o **Token plugin claude** atual na página de usuário, editar o conector e trocar o valor do header `authorization` |
| "Entidade não encontrada" | Entidade sem vínculo com o usuário | Pedir o vínculo ao administrador do EssentJus |
| Resultado cortado, títulos embaralhados, aviso "items compressed ... Retrieve more: hash=" | Proxy de compressão de contexto no Claude Code (por exemplo Headroom em `ANTHROPIC_BASE_URL`) | Usar o EssentJus pelo conector do app Claude (não passa pelo proxy) ou abrir o Claude Code com `claude --settings '{"env":{"ANTHROPIC_BASE_URL":"https://api.anthropic.com"}}'` |
| Ferramentas aparecem duas vezes | Conector e servidor local configurados juntos | Manter só o conector; remover o servidor local `essentjus` da configuração do Claude Desktop |
| "Funcionou ontem e parou" | Alguém clicou em Gerar novo token (o anterior deixa de valer) ou o token venceu | Copiar o **Token plugin claude** atual na página de usuário e atualizar o header do conector |
| Gravação recusada por token de confirmação | Prévia vencida (15 minutos) ou já usada | Gerar nova prévia; ver skill `essentjus-lancamento` |

## 5. Claude Code no terminal (opcional)

Quem também usa o Claude Code no terminal registra o servidor uma vez, com escopo de usuário. Oriente rodar no Terminal (o `read -s` pede o token sem mostrar e sem gravar no histórico):

```bash
read -r -s -p "Token EssentJus: " T; echo
claude mcp add --scope user --transport http essentjus https://app.essentjus.com.br/mcp --header "Authorization: Bearer $T"
unset T
claude mcp list | grep essentjus
```

No Windows (PowerShell): `$t = Read-Host "Token EssentJus"`, depois o mesmo `claude mcp add ... --header "Authorization: Bearer $t"` e `Remove-Variable t`.
