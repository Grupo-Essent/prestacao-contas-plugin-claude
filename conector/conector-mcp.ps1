# Ponte entre o Claude Desktop e o servidor MCP do EssentJus (Windows).
#
# O Claude Desktop inicia este script e conversa com ele pela entrada e saída
# padrão (uma mensagem JSON-RPC por linha). Cada mensagem é enviada ao servidor
# do EssentJus por HTTPS, com o token do usuário, e a resposta volta ao Claude.
#
# O token fica em %LOCALAPPDATA%\EssentJus\token.dat, protegido pelo Windows
# (DPAPI): só o seu usuário, neste computador, consegue abri-lo.
# Para gravar ou trocar o token, rode de novo o comando de conexão do manual.
# Usa só o que já vem no Windows (PowerShell 5.1 ou mais novo).

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Net.Http
$utf8 = New-Object System.Text.UTF8Encoding($false)
[Console]::InputEncoding = $utf8
[Console]::OutputEncoding = $utf8
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$url = if ($env:ESSENTJUS_MCP_URL) { $env:ESSENTJUS_MCP_URL } else { 'https://app.essentjus.com.br/mcp' }
$ajuda = 'Rode de novo o comando de conexão do EssentJus no Prompt de Comando (peça ao Claude: configure o EssentJus).'
$entrada = [Console]::In
$saida = [Console]::Out
$erro = [Console]::Error

function Ler-Token {
    if ($env:ESSENTJUS_TOKEN) { return $env:ESSENTJUS_TOKEN }   # só para testes
    $arquivo = Join-Path $env:LOCALAPPDATA 'EssentJus\token.dat'
    if (-not (Test-Path $arquivo)) { return $null }
    try {
        $seguro = Get-Content $arquivo -Raw | ConvertTo-SecureString
        $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($seguro)
        try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) }
        finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
    } catch { return $null }
}

function Escrever([string]$texto) { $saida.WriteLine($texto); $saida.Flush() }

function Responder-Erro([string]$linha, [int]$codigo, [string]$mensagem) {
    try { $msg = $linha | ConvertFrom-Json } catch { return }
    if ($null -eq $msg.PSObject.Properties['id'] -or $null -eq $msg.id) { return }
    $resposta = [ordered]@{ jsonrpc = '2.0'; id = $msg.id; error = [ordered]@{ code = $codigo; message = $mensagem } }
    Escrever ($resposta | ConvertTo-Json -Compress -Depth 5)
}

$token = Ler-Token
if (-not $token) { $erro.WriteLine("[essentjus] token não encontrado. $ajuda") }

$cliente = New-Object System.Net.Http.HttpClient
$cliente.Timeout = [TimeSpan]::FromMinutes(10)
$sessao = $null
$versao = $null

while ($null -ne ($linha = $entrada.ReadLine())) {
    if (-not $linha.Trim()) { continue }
    if (-not $token) { Responder-Erro $linha -32001 "Token do EssentJus não configurado neste computador. $ajuda"; continue }

    $req = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Post, $url)
    $req.Content = New-Object System.Net.Http.StringContent($linha, $utf8, 'application/json')
    [void]$req.Headers.TryAddWithoutValidation('Authorization', "Bearer $token")
    [void]$req.Headers.TryAddWithoutValidation('Accept', 'application/json, text/event-stream')
    if ($sessao) { [void]$req.Headers.TryAddWithoutValidation('Mcp-Session-Id', $sessao) }
    if ($versao) { [void]$req.Headers.TryAddWithoutValidation('MCP-Protocol-Version', $versao) }

    try { $resp = $cliente.SendAsync($req).GetAwaiter().GetResult() }
    catch {
        $erro.WriteLine("[essentjus] falha de rede: $($_.Exception.Message)")
        Responder-Erro $linha -32002 'Sem conexão com o EssentJus (app.essentjus.com.br). Verifique a internet e tente de novo.'
        continue
    }

    $valores = $null
    if ($resp.Headers.TryGetValues('Mcp-Session-Id', [ref]$valores)) { $sessao = @($valores)[0] }

    $codigo = [int]$resp.StatusCode
    $corpo = $resp.Content.ReadAsStringAsync().GetAwaiter().GetResult()
    if ($codigo -eq 401 -or $codigo -eq 403) {
        $erro.WriteLine("[essentjus] servidor recusou o token (HTTP $codigo)")
        Responder-Erro $linha -32001 "O EssentJus recusou o token (HTTP $codigo): ele mudou, venceu ou não é o Token plugin claude. $ajuda"
        continue
    }
    if ($codigo -lt 200 -or $codigo -ge 300) {
        $erro.WriteLine("[essentjus] HTTP ${codigo}: $corpo")
        Responder-Erro $linha -32003 "O EssentJus respondeu com erro HTTP $codigo. Tente de novo em instantes."
        continue
    }
    if (-not $corpo) { continue }   # 202: notificação aceita, sem resposta

    $tipo = ''
    if ($resp.Content.Headers.ContentType) { $tipo = $resp.Content.Headers.ContentType.MediaType }
    if ($tipo -eq 'text/event-stream') {
        foreach ($l in ($corpo -split "`r?`n")) {
            if ($l.StartsWith('data:')) {
                $dado = $l.Substring(5).TrimStart()
                if ($dado) { Escrever $dado }
            }
        }
    } else {
        Escrever ($corpo -replace "`r?`n", '')
    }

    if (-not $versao -and $linha -match '"method"\s*:\s*"initialize"' -and $corpo -match '"protocolVersion"\s*:\s*"([^"]+)"') {
        $versao = $Matches[1]
    }
}

# Fim da conversa: encerra a sessão no servidor.
if ($sessao -and $token) {
    try {
        $req = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Delete, $url)
        [void]$req.Headers.TryAddWithoutValidation('Authorization', "Bearer $token")
        [void]$req.Headers.TryAddWithoutValidation('Mcp-Session-Id', $sessao)
        [void]$cliente.SendAsync($req).Wait(5000)
    } catch { }
}
