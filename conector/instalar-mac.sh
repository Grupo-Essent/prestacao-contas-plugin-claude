#!/bin/bash
# Conecta o Claude Desktop ao EssentJus neste Mac.
#
# Uso (Terminal):
#   curl -fsSL https://raw.githubusercontent.com/Grupo-Essent/prestacao-contas-plugin-claude/main/conector/instalar-mac.sh | bash
#
# O que faz:
#   1. pede o Token plugin claude (o que você cola não aparece na tela);
#   2. confere o token com o servidor do EssentJus;
#   3. guarda o token nas Chaves do macOS (nada de token em arquivo);
#   4. instala a ponte em ~/Library/Application Support/EssentJus;
#   5. registra o servidor "essentjus" no Claude Desktop (com cópia de segurança da configuração).
# Rodar de novo troca o token. Não usa nada além do que já vem no macOS.

set -e

BASE="${ESSENTJUS_BASE:-https://raw.githubusercontent.com/Grupo-Essent/prestacao-contas-plugin-claude/main/conector}"
URL="https://app.essentjus.com.br/mcp"
SERVICO="essentjus-claude"
DIR="$HOME/Library/Application Support/EssentJus"
PONTE="$DIR/conector-mcp.sh"
CLAUDE_DIR="$HOME/Library/Application Support/Claude"
CFG="$CLAUDE_DIR/claude_desktop_config.json"

falha() { printf '\n✗ %s\n\n' "$*" >&2; exit 1; }

printf '\n== Conexão do Claude com o EssentJus ==\n\n'

[ "$(uname)" = "Darwin" ] || falha "Este comando é para Mac. No Windows, use o comando para Windows do manual."
[ -d "$CLAUDE_DIR" ] || falha "Não encontrei o Claude Desktop neste Mac. Instale e abra o Claude Desktop uma vez, depois rode este comando de novo."

printf 'Abra a sua página de usuário no EssentJus e clique em Copiar ao lado de "Token plugin claude".\n'
printf 'Cole aqui e tecle Enter. Por segurança, nada aparece enquanto você cola.\n\n'
IFS= read -r -s -p "Token plugin claude: " TOKEN < /dev/tty || true
printf '\n'
TOKEN=$(printf '%s' "$TOKEN" | tr -d '[:space:]')
case "$TOKEN" in [Bb]earer*) TOKEN="${TOKEN#?earer}" ;; esac
[ -n "$TOKEN" ] || falha "Nenhum token informado. Nada foi alterado."

umask 077
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
printf 'header = "Authorization: Bearer %s"\n' "$TOKEN" > "$TMP/auth"

printf 'Conferindo o token com o EssentJus... '
CODIGO=$(curl -sS -K "$TMP/auth" -X POST "$URL" \
  -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' \
  --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"essentjus-instalador","version":"1"}}}' \
  -o /dev/null -w '%{http_code}' --connect-timeout 20 --max-time 60) || CODIGO="rede"
case "$CODIGO" in
  2??) printf 'ok.\n' ;;
  401|403) printf '\n'; falha "O EssentJus recusou o token. Confira se copiou o \"Token plugin claude\" (não o Token de Integração) e rode o comando de novo. Nada foi alterado." ;;
  rede) printf '\n'; falha "Sem conexão com app.essentjus.com.br. Verifique a internet e rode o comando de novo. Nada foi alterado." ;;
  *) printf '\n'; falha "O EssentJus respondeu com erro HTTP $CODIGO. Tente de novo em instantes. Nada foi alterado." ;;
esac

printf 'Guardando o token nas Chaves do macOS... '
# O token vai pela entrada padrão do "security -i", e não pela linha de comando.
printf 'add-generic-password -U -s "%s" -a "%s" -l "EssentJus (Claude)" -T /usr/bin/security -w "%s"\n' \
  "$SERVICO" "$USER" "$TOKEN" | security -i >/dev/null 2>&1 || true
[ "$(security find-generic-password -s "$SERVICO" -a "$USER" -w 2>/dev/null)" = "$TOKEN" ] \
  || falha "Não consegui gravar o token nas Chaves do macOS. Desbloqueie o Mac e rode o comando de novo."
TOKEN=""
printf 'ok.\n'

printf 'Instalando a ponte do EssentJus... '
mkdir -p "$DIR"
curl -fsSL "$BASE/conector-mcp.sh" -o "$TMP/ponte" || falha "Não consegui baixar a ponte do EssentJus. Verifique a internet e rode o comando de novo."
head -1 "$TMP/ponte" | grep -q '^#!/bin/bash' || falha "O arquivo baixado não é a ponte do EssentJus. Avise a equipe pelo sistema de chamados."
mv "$TMP/ponte" "$PONTE"
chmod 700 "$PONTE"
printf 'ok.\n'

printf 'Registrando o EssentJus no Claude Desktop... '
if [ -f "$CFG" ]; then
  cp "$CFG" "$CFG.bak-essentjus-$(date +%Y%m%d%H%M%S)"
fi
osascript -l JavaScript - "$CFG" "$PONTE" > "$TMP/js" 2>&1 <<'JS' || { cat "$TMP/js" >&2; falha "Não consegui atualizar a configuração do Claude Desktop. A cópia de segurança ficou ao lado do arquivo original."; }
function run(argv) {
  ObjC.import('Foundation');
  var caminho = argv[0], ponte = argv[1];
  var cfg = {};
  if ($.NSFileManager.defaultManager.fileExistsAtPath(caminho)) {
    var texto = ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(caminho, $.NSUTF8StringEncoding, null));
    if (texto && texto.trim()) cfg = JSON.parse(texto);
  }
  if (!cfg.mcpServers || typeof cfg.mcpServers !== 'object') cfg.mcpServers = {};
  cfg.mcpServers.essentjus = { command: '/bin/bash', args: [ponte] };
  var ok = $(JSON.stringify(cfg, null, 2) + '\n').writeToFileAtomicallyEncodingError(caminho, true, $.NSUTF8StringEncoding, null);
  if (!ok) throw new Error('falha ao gravar ' + caminho);
  return 'ok';
}
JS
printf 'ok.\n'

cat <<'FIM'

✓ Pronto. O EssentJus está conectado neste Mac.

Agora:
  1. Feche o Claude por completo (Cmd+Q) e abra de novo.
  2. Numa tarefa nova, peça: teste a conexão com o EssentJus

Se você tinha adicionado o EssentJus antes em Conectores, remova esse conector
para as ferramentas não aparecerem duas vezes.
Para trocar o token, rode este mesmo comando de novo.

FIM
