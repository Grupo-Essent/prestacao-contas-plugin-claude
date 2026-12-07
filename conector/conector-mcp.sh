#!/bin/bash
# Ponte entre o Claude Desktop e o servidor MCP do EssentJus (macOS).
#
# O Claude Desktop inicia este script e conversa com ele pela entrada e saída
# padrão (uma mensagem JSON-RPC por linha). Cada mensagem é enviada ao servidor
# do EssentJus por HTTPS, com o token do usuário, e a resposta volta ao Claude.
#
# O token não fica em arquivo: é lido das Chaves do macOS a cada início.
# Para gravar ou trocar o token, rode de novo o comando de conexão do manual.
# Usa só o que já vem no macOS (bash, curl, security).

URL="${ESSENTJUS_MCP_URL:-https://app.essentjus.com.br/mcp}"
SERVICO="essentjus-claude"
AJUDA="Rode de novo o comando de conexão do EssentJus no Terminal (peça ao Claude: configure o EssentJus)."

log() { printf '[essentjus] %s\n' "$*" >&2; }

ler_token() {
  if [ "$(uname)" = "Darwin" ]; then
    security find-generic-password -s "$SERVICO" -a "$USER" -w 2>/dev/null
  else
    printf '%s' "${ESSENTJUS_TOKEN:-}"   # só para testes fora do macOS
  fi
}

umask 077
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

TOKEN="$(ler_token)"
if [ -n "$TOKEN" ]; then
  # O token vai para o curl por arquivo de configuração (permissão só do usuário),
  # nunca pela linha de comando, onde outros processos poderiam vê-lo.
  printf 'header = "Authorization: Bearer %s"\n' "$TOKEN" > "$TMP/auth"
  TOKEN=""
else
  log "token não encontrado nas Chaves do macOS. $AJUDA"
fi

SESSAO=""
VERSAO=""

# Responde com erro JSON-RPC quando a mensagem tem id (requisição).
responder_erro() {
  local id
  id=$(printf '%s' "$1" | sed -nE 's/.*"id"[[:space:]]*:[[:space:]]*("[^"]*"|-?[0-9]+).*/\1/p' | head -1)
  [ -n "$id" ] || return 0
  printf '{"jsonrpc":"2.0","id":%s,"error":{"code":%s,"message":"%s"}}\n' "$id" "$2" "$3"
}

while IFS= read -r linha || [ -n "$linha" ]; do
  case "$linha" in *[![:space:]]*) ;; *) continue ;; esac

  if [ ! -s "$TMP/auth" ]; then
    responder_erro "$linha" -32001 "Token do EssentJus não configurado neste computador. $AJUDA"
    continue
  fi

  extra=()
  [ -n "$SESSAO" ] && extra+=(-H "Mcp-Session-Id: $SESSAO")
  [ -n "$VERSAO" ] && extra+=(-H "MCP-Protocol-Version: $VERSAO")

  : > "$TMP/h"; : > "$TMP/b"
  codigo=$(printf '%s' "$linha" | curl -sS -K "$TMP/auth" -X POST "$URL" \
    -H 'Content-Type: application/json' \
    -H 'Accept: application/json, text/event-stream' \
    ${extra[@]+"${extra[@]}"} \
    --data-binary @- -D "$TMP/h" -o "$TMP/b" -w '%{http_code}' \
    --connect-timeout 20 --max-time 600 2>"$TMP/e")
  if [ $? -ne 0 ]; then
    log "falha de rede: $(tr '\n' ' ' < "$TMP/e")"
    responder_erro "$linha" -32002 "Sem conexão com o EssentJus (app.essentjus.com.br). Verifique a internet e tente de novo."
    continue
  fi

  sid=$(grep -i '^mcp-session-id:' "$TMP/h" | tail -1 | cut -d: -f2- | tr -d ' \r')
  [ -n "$sid" ] && SESSAO="$sid"

  case "$codigo" in
    2??) ;;
    401|403)
      log "servidor recusou o token (HTTP $codigo)"
      responder_erro "$linha" -32001 "O EssentJus recusou o token (HTTP $codigo): ele mudou, venceu ou não é o Token plugin claude. $AJUDA"
      continue ;;
    *)
      log "HTTP $codigo: $(head -c 300 "$TMP/b" | tr '\n' ' ')"
      responder_erro "$linha" -32003 "O EssentJus respondeu com erro HTTP $codigo. Tente de novo em instantes."
      continue ;;
  esac

  [ -s "$TMP/b" ] || continue   # 202: notificação aceita, sem resposta

  if grep -qi '^content-type:[[:space:]]*text/event-stream' "$TMP/h"; then
    sed -n 's/^data:[[:space:]]\{0,1\}//p' "$TMP/b" | tr -d '\r' | while IFS= read -r dado; do
      [ -n "$dado" ] && printf '%s\n' "$dado"
    done
  else
    tr -d '\r\n' < "$TMP/b"
    printf '\n'
  fi

  if [ -z "$VERSAO" ]; then
    case "$linha" in *'"initialize"'*)
      VERSAO=$(grep -o '"protocolVersion"[[:space:]]*:[[:space:]]*"[^"]*"' "$TMP/b" | head -1 | sed 's/.*"\([^"]*\)"$/\1/') ;;
    esac
  fi
done

# Fim da conversa: encerra a sessão no servidor (sem esperar resposta).
if [ -n "$SESSAO" ] && [ -s "$TMP/auth" ]; then
  curl -sS -K "$TMP/auth" -X DELETE "$URL" -H "Mcp-Session-Id: $SESSAO" -o /dev/null --max-time 5 2>/dev/null
fi
