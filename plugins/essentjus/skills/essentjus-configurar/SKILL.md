---
name: essentjus-configurar
description: Configura e diagnostica a conexão do Claude com o EssentJus pelo comando de conexão no Terminal (Mac) ou Prompt de Comando (Windows). Use no primeiro uso do EssentJus no computador, quando o usuário pedir para "configurar o EssentJus", "conectar o EssentJus", "trocar o token", "instalar o MCP do EssentJus", "testar a conexão", quando as ferramentas do EssentJus não estiverem disponíveis, ou quando aparecer erro 401, "Entidade não encontrada", resposta cortada, "items compressed" ou ferramenta que não responde.
---

# EssentJus: configurar e diagnosticar a conexão

A conexão com o EssentJus é feita uma vez por computador, por um comando que o próprio usuário roda no Terminal (Mac) ou no Prompt de Comando (Windows). O comando pede o token pessoal ali mesmo, confere com o servidor, guarda o token no cofre do sistema (Chaves do macOS ou proteção DPAPI do Windows) e registra o servidor `essentjus` no Claude Desktop. Não precisa instalar nada além disso.

Regra fixa: nunca peça, leia, digite ou repita o token. O token só é colado pelo usuário no Terminal ou no Prompt de Comando, quando o comando pedir. Se ele colar o token no chat, avise que ficou exposto e oriente gerar um novo antes de rodar o comando.

## 1. Verificar se já está conectado

1. Procure ferramentas do EssentJus nesta conversa (por exemplo `listar_entidades`, `consultar_base_conhecimento`; podem ter prefixo `essentjus`). Se houver busca de ferramentas, procure por "essentjus listar_entidades".
2. Se existirem, faça o teste da seção 3. Se o teste voltar erro dizendo que o token não está configurado ou foi recusado, siga a seção 2 para gravar o token de novo.
3. Se não existirem, é o primeiro uso neste computador: siga a seção 2. Não pergunte se o conector já foi adicionado.

## 2. Conectar pelo comando (primeiro uso ou troca de token)

Se não souber o sistema do computador, pergunte apenas: "Seu computador é Mac ou Windows?". Depois apresente só o bloco do sistema certo, numerado, de uma vez.

**Mac**

1. Abra o Terminal: tecle Cmd+Espaço, digite **Terminal** e tecle Enter.
2. Copie o comando abaixo, cole no Terminal e tecle Enter:
   ```
   curl -fsSL https://raw.githubusercontent.com/Grupo-Essent/prestacao-contas-plugin-claude/main/conector/instalar-mac.sh | bash
   ```
3. Quando aparecer **Token plugin claude:**, abra o EssentJus, clique no seu nome no canto superior direito e, na sua página de usuário, clique em **Copiar** ao lado de **Token plugin claude**. Volte ao Terminal, cole com Cmd+V e tecle Enter. Nada aparece enquanto você cola: é proteção.
4. Espere a mensagem **Pronto**. Feche o Claude por completo (Cmd+Q) e abra de novo.
5. Numa tarefa nova, peça: **teste a conexão com o EssentJus**.

**Windows**

1. Abra o Prompt de Comando: tecle Windows, digite **cmd** e tecle Enter.
2. Copie o comando abaixo, cole no Prompt de Comando (botão direito do mouse) e tecle Enter:
   ```
   powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/Grupo-Essent/prestacao-contas-plugin-claude/main/conector/instalar-windows.ps1 | iex"
   ```
3. Quando aparecer **Token plugin claude**, abra o EssentJus, clique no seu nome no canto superior direito e, na sua página de usuário, clique em **Copiar** ao lado de **Token plugin claude**. Volte ao Prompt de Comando, cole com o botão direito do mouse e tecle Enter. Aparecem só asteriscos: é proteção.
4. Espere a mensagem **Pronto**. Feche o Claude por completo (botão direito no ícone do Claude perto do relógio > Sair) e abra de novo.
5. Numa tarefa nova, peça: **teste a conexão com o EssentJus**.

Junto dos passos, avise:

- Use o **Token plugin claude**, não o Token de Integração. A página de usuário mostra o token por inteiro: não compartilhe a tela nem tire print dela.
- Cada pessoa usa o próprio token. Para trocar o token, basta rodar o mesmo comando de novo.
- Se o EssentJus já tinha sido adicionado em **Conectores**, remova esse conector para as ferramentas não aparecerem duas vezes.

Mensagens que o comando pode mostrar:

| Mensagem | O que fazer |
| --- | --- |
| Não encontrei o Claude Desktop | Instalar e abrir o Claude Desktop uma vez, depois rodar o comando de novo |
| O EssentJus recusou o token | Copiar de novo o **Token plugin claude** (não o Token de Integração) e rodar o comando de novo |
| Sem conexão com app.essentjus.com.br | Verificar a internet ou a VPN e rodar de novo |
| Não consegui gravar o token nas Chaves | Desbloquear o Mac e rodar de novo |

O comando vale para o Claude Desktop deste computador (Chat e tarefas do Cowork). No Claude pelo navegador ou no celular, quem precisar usa a alternativa da seção 2B.

### 2B. Alternativa: conector personalizado (Claude no navegador)

Só quando o usuário precisar do EssentJus fora do Claude Desktop. Em **Plugins** > **Adicionar** > **Adicionar conector personalizado**: nome `essentjus`, URL `https://app.essentjus.com.br/mcp`, autenticação sem login (**No sign-in**) e cabeçalho `authorization` com o valor `Bearer ` (com espaço) seguido do token, marcado como obrigatório. Quem usa o comando da seção 2 no Claude Desktop não deve adicionar este conector, para não duplicar as ferramentas.

## 3. Testar

1. Chame `consultar_base_conhecimento` com a pergunta "Para que serve a nota explicativa na prestação de contas?". Sucesso: volta trecho com `document_title`.
2. Chame `listar_entidades` sem parâmetros. Sucesso: volta lista paginada com as entidades do usuário. Informe quantas entidades o usuário acessa (campo de total da paginação).
3. Informe o resultado em uma linha por teste. Se ambos passarem, diga que está pronto e sugira dois pedidos de exemplo.

## 4. Diagnóstico

| Sintoma | Causa provável | Orientação |
| --- | --- | --- |
| Ferramentas do EssentJus ausentes | Comando de conexão ainda não rodado neste computador, ou Claude não foi reaberto depois dele | Seção 2; se já rodou, fechar o Claude por completo e abrir de novo |
| Erro 401, "recusou o token" ou "token não configurado" | Token errado (por exemplo, o Token de Integração), renovado, vencido, usuário inativo, ou comando nunca rodado neste computador | Rodar de novo o comando da seção 2 com o **Token plugin claude** atual |
| "Entidade não encontrada" | Entidade sem vínculo com o usuário | Pedir o vínculo ao administrador do EssentJus |
| Resultado cortado, títulos embaralhados, aviso "items compressed ... Retrieve more: hash=" | Proxy de compressão de contexto no Claude Code (por exemplo Headroom em `ANTHROPIC_BASE_URL`) | Usar o EssentJus pelo Claude Desktop (não passa pelo proxy) ou abrir o Claude Code com `claude --settings '{"env":{"ANTHROPIC_BASE_URL":"https://api.anthropic.com"}}'` |
| Ferramentas aparecem duas vezes | Conector personalizado e comando de conexão configurados juntos | Manter o comando; remover o conector `essentjus` em **Conectores** |
| "Funcionou ontem e parou" | Alguém clicou em Gerar novo token (o anterior deixa de valer) ou o token venceu | Rodar de novo o comando da seção 2 com o **Token plugin claude** atual |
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
