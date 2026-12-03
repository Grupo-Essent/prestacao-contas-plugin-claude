#!/usr/bin/env bash
# Valida o plugin e gera dist/essentjus-<versao>.plugin para distribuição.
# Uso: scripts/empacotar.sh
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
PLUGIN="$RAIZ/plugins/essentjus"
VERSAO="$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['version'])" "$PLUGIN/.claude-plugin/plugin.json")"
VMKT="$(python3 -c "import json,sys;print([p for p in json.load(open(sys.argv[1]))['plugins'] if p['name']=='essentjus'][0]['version'])" "$RAIZ/.claude-plugin/marketplace.json")"
if [ "$VERSAO" != "$VMKT" ]; then
  echo "ERRO: versão do plugin ($VERSAO) diferente da versão no marketplace.json ($VMKT)." >&2; exit 1
fi
grep -q "| $VERSAO |" "$RAIZ/CHANGELOG.md" || { echo "ERRO: versão $VERSAO não está no CHANGELOG.md." >&2; exit 1; }
if command -v claude >/dev/null 2>&1; then
  claude plugin validate "$PLUGIN/.claude-plugin/plugin.json"
  claude plugin validate "$RAIZ/.claude-plugin/marketplace.json"
else
  echo "AVISO: claude CLI não encontrado; validação oficial não executada." >&2
fi
mkdir -p "$RAIZ/dist"
SAIDA="$RAIZ/dist/essentjus-$VERSAO.plugin"
rm -f "$SAIDA"
(cd "$PLUGIN" && zip -rq "$SAIDA" . -x "*.DS_Store")
echo "Gerado: $SAIDA"
