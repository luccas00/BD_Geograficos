param(
    [ValidateSet('start', 'stop', 'reset', 'admin')]
    [string]$Action = 'start'
)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

function Invoke-Docker {
    param([string[]]$Arguments)
    & docker @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Docker falhou (codigo $LASTEXITCODE): docker $($Arguments -join ' ')"
    }
}

function Get-FreePort {
    param([int]$InitialPort)
    for ($port = $InitialPort; $port -le 65535; $port++) {
        $listeners = [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
        if ($listeners.Port -contains $port) { continue }
        $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, $port)
        try {
            $listener.ExclusiveAddressUse = $true
            $listener.Start()
            return $port
        } catch [System.Net.Sockets.SocketException] {
            # Porta em uso ou reservada pelo Windows; tenta a proxima.
        } finally {
            $listener.Stop()
        }
    }
    throw 'Nenhuma porta TCP livre encontrada.'
}

function Open-Portal {
    param([string]$Url)
    try { Start-Process $Url } catch { Write-Host "Abra no navegador: $Url" }
}

function Read-ProjectPort {
    param([string]$Name, [int]$Default)
    if (Test-Path -LiteralPath '.env') {
        $entry = Get-Content -LiteralPath '.env' | Where-Object { $_ -match "^$Name=(\d+)\s*$" } | Select-Object -First 1
        if ($entry -match "^$Name=(\d+)\s*$") { return [int]$Matches[1] }
    }
    return $Default
}

try {
    if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
        throw 'Docker nao encontrado. Instale o Docker Desktop.'
    }
    Invoke-Docker -Arguments @('compose', 'version') | Out-Null
    $osType = Invoke-Docker -Arguments @('info', '--format', '{{.OSType}}')
    if ("$osType".Trim() -ne 'linux') { throw 'Use o Docker Desktop com Linux containers.' }

    switch ($Action) {
        'stop' {
            Invoke-Docker -Arguments @('compose','--profile','admin','down','--remove-orphans')
            Write-Host 'Ambiente parado. Dados preservados.'
        }
        'reset' {
            $confirmation = Read-Host 'ATENCAO: todos os volumes e dados locais serao apagados. Digite SIM para continuar'
            if ($confirmation -cne 'SIM') { Write-Host 'Operacao cancelada.'; exit 0 }
            Invoke-Docker -Arguments @('compose','--profile','admin','down','-v','--remove-orphans')
            if (Test-Path -LiteralPath '.env') { Remove-Item -LiteralPath '.env' -Force }
            Write-Host 'Banco e volumes removidos. Execute start.bat para uma carga limpa.'
        }
        'admin' {
            if (-not (Test-Path -LiteralPath '.env')) { throw 'Execute start.bat primeiro.' }
            $env:APP_PORT = [string](Read-ProjectPort -Name 'APP_PORT' -Default 8080)
            $env:DB_PORT = [string](Read-ProjectPort -Name 'DB_PORT' -Default 55433)
            $env:PGADMIN_PORT = [string](Read-ProjectPort -Name 'PGADMIN_PORT' -Default 5051)
            Invoke-Docker -Arguments @('compose','--profile','admin','up','-d','pgadmin')
            $URL = "http://localhost:$env:PGADMIN_PORT"
            Write-Host "pgAdmin: $URL"
            Write-Host 'Login: admin@admin.com | Senha: admin'
            Write-Host 'Servidor: GeoSaude MG | Senha PostgreSQL: postgres'
            Open-Portal -Url $URL
        }
        'start' {
            Invoke-Docker -Arguments @('compose','--profile','admin','down','--remove-orphans')
            $APP_PORT = Get-FreePort -InitialPort 8080
            $DB_PORT = Get-FreePort -InitialPort 55433
            $PGADMIN_PORT = Get-FreePort -InitialPort 5051
            # ASCII, sem BOM, finais LF: compativel com Docker Compose e Bash.
            [System.IO.File]::WriteAllText((Join-Path $PSScriptRoot '.env'), "APP_PORT=$APP_PORT`nDB_PORT=$DB_PORT`nPGADMIN_PORT=$PGADMIN_PORT`n", [System.Text.Encoding]::ASCII)
            $env:APP_PORT = [string]$APP_PORT
            $env:DB_PORT = [string]$DB_PORT
            $env:PGADMIN_PORT = [string]$PGADMIN_PORT
            $URL = "http://localhost:$APP_PORT"
            Write-Host '=============================================='
            Write-Host ' GeoSaude MG'
            Write-Host '=============================================='
            Write-Host "Aplicacao: $URL"
            Write-Host "PostgreSQL: localhost:$DB_PORT"
            Write-Host '[1/4] Construindo imagens Docker...'
            Invoke-Docker -Arguments @('compose','build')
            Write-Host '[2/4] Iniciando PostGIS...'
            Invoke-Docker -Arguments @('compose','up','-d','db')
            Write-Host '[3/4] Carregando dados publicos IBGE + CNES...'
            Invoke-Docker -Arguments @('compose','up','-d','importer')
            $IMPORTER_ID = Invoke-Docker -Arguments @('compose','ps','-a','-q','importer')
            if (-not $IMPORTER_ID) { throw 'Container do importador nao encontrado.' }
            Invoke-Docker -Arguments @('logs','-f',"$IMPORTER_ID")
            $IMPORT_EXIT = Invoke-Docker -Arguments @('wait',"$IMPORTER_ID")
            if ("$IMPORT_EXIT".Trim() -ne '0') { throw "Importacao terminou com codigo $IMPORT_EXIT. Consulte: docker compose logs importer" }
            Write-Host '[4/4] Iniciando aplicacao...'
            Invoke-Docker -Arguments @('compose','up','-d','--no-deps','app')
            $APP_ID = Invoke-Docker -Arguments @('compose','ps','-q','app')
            if (-not $APP_ID) { throw 'Container da aplicacao nao encontrado.' }
            $READY = $false
            for ($i = 0; $i -lt 60; $i++) {
                $STATUS = Invoke-Docker -Arguments @('inspect','--format','{{.State.Health.Status}}',"$APP_ID")
                if ("$STATUS".Trim() -eq 'healthy') { $READY = $true; break }
                if ("$STATUS".Trim() -eq 'unhealthy') { break }
                Start-Sleep -Seconds 2
            }
            if (-not $READY) { throw 'Aplicacao nao ficou saudavel. Consulte: docker compose logs app' }
            Write-Host '=============================================='
            Write-Host ' AMBIENTE PRONTO'
            Write-Host '=============================================='
            Write-Host "Portal: $URL"
            Write-Host "PostgreSQL: localhost:$DB_PORT | Banco: geosaude | Usuario: postgres | Senha: postgres"
            Write-Host 'Para abrir pgAdmin: admin.bat'
            Open-Portal -Url $URL
        }
    }
    exit 0
} catch {
    Write-Host "ERRO: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
