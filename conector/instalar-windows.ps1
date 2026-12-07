# Conecta o Claude Desktop ao EssentJus neste computador Windows.
#
# Uso (Prompt de Comando ou PowerShell):
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/Grupo-Essent/prestacao-contas-plugin-claude/main/conector/instalar-windows.ps1 | iex"
#
# O que faz:
#   1. pede o Token plugin claude (o que você cola não aparece na tela);
#   2. confere o token com o servidor do EssentJus;
#   3. guarda o token protegido pelo Windows (DPAPI, só o seu usuário abre);
#   4. instala a ponte em %LOCALAPPDATA%\EssentJus;
#   5. registra o servidor "essentjus" no Claude Desktop (com cópia de segurança da configuração).
# Rodar de novo troca o token. Não usa nada além do que já vem no Windows.

& {
    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $base = if ($env:ESSENTJUS_BASE) { $env:ESSENTJUS_BASE } else { 'https://raw.githubusercontent.com/Grupo-Essent/prestacao-contas-plugin-claude/main/conector' }
    $url = 'https://app.essentjus.com.br/mcp'
    $dir = Join-Path $env:LOCALAPPDATA 'EssentJus'
    $ponte = Join-Path $dir 'conector-mcp.ps1'
    $arquivoToken = Join-Path $dir 'token.dat'

    function Falha([string]$msg) {
        Write-Host ''
        Write-Host "X $msg" -ForegroundColor Red
        Write-Host ''
        throw 'essentjus-instalacao-interrompida'
    }

    try {
        Write-Host ''
        Write-Host '== Conexão do Claude com o EssentJus ==' -ForegroundColor Cyan
        Write-Host ''

        # Pasta de configuração do Claude Desktop (instalador comum ou Microsoft Store).
        $claudeDir = Join-Path $env:APPDATA 'Claude'
        if (-not (Test-Path $claudeDir)) {
            $loja = Get-ChildItem (Join-Path $env:LOCALAPPDATA 'Packages') -Directory -Filter '*Claude*' -ErrorAction SilentlyContinue |
                ForEach-Object { Join-Path $_.FullName 'LocalCache\Roaming\Claude' } |
                Where-Object { Test-Path $_ } | Select-Object -First 1
            if ($loja) { $claudeDir = $loja }
        }
        if (-not (Test-Path $claudeDir)) { Falha 'Não encontrei o Claude Desktop neste computador. Instale e abra o Claude Desktop uma vez, depois rode este comando de novo.' }
        $cfg = Join-Path $claudeDir 'claude_desktop_config.json'

        Write-Host 'Abra a sua página de usuário no EssentJus e clique em Copiar ao lado de "Token plugin claude".'
        Write-Host 'Cole aqui (botão direito do mouse ou Ctrl+V) e tecle Enter. Por segurança, aparecem só asteriscos.'
        Write-Host ''
        $seguro = Read-Host 'Token plugin claude' -AsSecureString
        $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($seguro)
        try { $token = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
        $token = ($token -replace '\s', '') -replace '^[Bb]earer', ''
        if (-not $token) { Falha 'Nenhum token informado. Nada foi alterado.' }

        Write-Host -NoNewline 'Conferindo o token com o EssentJus... '
        $corpo = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"essentjus-instalador","version":"1"}}}'
        try {
            $r = Invoke-WebRequest -Uri $url -Method Post -UseBasicParsing -Body $corpo -ContentType 'application/json' `
                -Headers @{ Authorization = "Bearer $token"; Accept = 'application/json, text/event-stream' } -TimeoutSec 60
            Write-Host 'ok.'
        } catch {
            $codigo = $null
            if ($_.Exception.Response) { $codigo = [int]$_.Exception.Response.StatusCode }
            if ($codigo -eq 401 -or $codigo -eq 403) { Falha 'O EssentJus recusou o token. Confira se copiou o "Token plugin claude" (não o Token de Integração) e rode o comando de novo. Nada foi alterado.' }
            elseif ($codigo) { Falha "O EssentJus respondeu com erro HTTP $codigo. Tente de novo em instantes. Nada foi alterado." }
            else { Falha 'Sem conexão com app.essentjus.com.br. Verifique a internet e rode o comando de novo. Nada foi alterado.' }
        }

        Write-Host -NoNewline 'Guardando o token protegido pelo Windows... '
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        ConvertTo-SecureString $token -AsPlainText -Force | ConvertFrom-SecureString | Set-Content -Path $arquivoToken -Encoding ASCII
        $token = $null
        Write-Host 'ok.'

        Write-Host -NoNewline 'Instalando a ponte do EssentJus... '
        $conteudo = (Invoke-WebRequest -Uri "$base/conector-mcp.ps1" -UseBasicParsing -TimeoutSec 60).Content
        if ($conteudo -is [byte[]]) { $conteudo = [Text.Encoding]::UTF8.GetString($conteudo) }
        if ($conteudo -notmatch 'Ponte entre o Claude Desktop e o servidor MCP do EssentJus') { Falha 'O arquivo baixado não é a ponte do EssentJus. Avise a equipe pelo sistema de chamados.' }
        # Com BOM, para o PowerShell 5.1 ler os acentos corretamente.
        [IO.File]::WriteAllText($ponte, $conteudo, (New-Object System.Text.UTF8Encoding($true)))
        Write-Host 'ok.'

        Write-Host -NoNewline 'Registrando o EssentJus no Claude Desktop... '
        $config = New-Object PSObject
        if (Test-Path $cfg) {
            Copy-Item $cfg "$cfg.bak-essentjus-$(Get-Date -Format yyyyMMddHHmmss)"
            $texto = [IO.File]::ReadAllText($cfg)
            if ($texto.Trim()) { $config = $texto | ConvertFrom-Json }
        }
        if (-not $config.PSObject.Properties['mcpServers'] -or $null -eq $config.mcpServers) {
            $config | Add-Member -NotePropertyName mcpServers -NotePropertyValue (New-Object PSObject) -Force
        }
        $servidor = [ordered]@{
            command = 'powershell.exe'
            args    = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $ponte)
        }
        $config.mcpServers | Add-Member -NotePropertyName essentjus -NotePropertyValue ([pscustomobject]$servidor) -Force
        [IO.File]::WriteAllText($cfg, ($config | ConvertTo-Json -Depth 32), (New-Object System.Text.UTF8Encoding($false)))
        Write-Host 'ok.'

        Write-Host ''
        Write-Host 'Pronto. O EssentJus está conectado neste computador.' -ForegroundColor Green
        Write-Host ''
        Write-Host 'Agora:'
        Write-Host '  1. Feche o Claude por completo (clique com o botão direito no ícone do Claude perto do relógio e escolha Sair) e abra de novo.'
        Write-Host '  2. Numa tarefa nova, peça: teste a conexão com o EssentJus'
        Write-Host ''
        Write-Host 'Se você tinha adicionado o EssentJus antes em Conectores, remova esse conector'
        Write-Host 'para as ferramentas não aparecerem duas vezes.'
        Write-Host 'Para trocar o token, rode este mesmo comando de novo.'
        Write-Host ''
    } catch {
        if ($_.Exception.Message -ne 'essentjus-instalacao-interrompida') {
            Write-Host ''
            Write-Host "X Erro inesperado: $($_.Exception.Message)" -ForegroundColor Red
            Write-Host '  Avise a equipe pelo sistema de chamados com esta mensagem.'
        }
    }
}
