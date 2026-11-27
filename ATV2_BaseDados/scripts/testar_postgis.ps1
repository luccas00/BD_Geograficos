$ErrorActionPreference = "Stop"

Set-Location (Join-Path $PSScriptRoot "..")

Write-Host "Removendo ambiente anterior..."
docker compose down -v

if ($LASTEXITCODE -ne 0) {
    throw "Falha ao remover o ambiente Docker anterior."
}

Write-Host "Iniciando PostgreSQL/PostGIS..."
docker compose up -d

if ($LASTEXITCODE -ne 0) {
    throw "Falha ao iniciar o ambiente Docker."
}

Write-Host "Aguardando o PostGIS ficar estavel..."

$maxTentativas = 90
$sucessosConsecutivos = 0

for ($i = 1; $i -le $maxTentativas; $i++) {

    docker compose exec -T db pg_isready -U postgres -d bd_geografica *> $null

    if ($LASTEXITCODE -eq 0) {
        $sucessosConsecutivos++
    }
    else {
        $sucessosConsecutivos = 0
    }

    # Exige 5 respostas positivas consecutivas para evitar
    # o PostgreSQL temporário usado na primeira inicialização.
    if ($sucessosConsecutivos -ge 5) {
        break
    }

    Start-Sleep -Seconds 1
}

if ($sucessosConsecutivos -lt 5) {
    throw "PostGIS nao ficou estavel dentro do tempo esperado."
}

Write-Host "Executando schema.sql..."
docker compose exec -T db psql `
    -v ON_ERROR_STOP=1 `
    -U postgres `
    -d bd_geografica `
    -f /sql/schema.sql

if ($LASTEXITCODE -ne 0) {
    throw "Falha na execucao de schema.sql."
}

Write-Host "Carregando dados..."
docker compose exec -T db psql `
    -v ON_ERROR_STOP=1 `
    -U postgres `
    -d bd_geografica `
    -f /sql/dados.sql

if ($LASTEXITCODE -ne 0) {
    throw "Falha na execucao de dados.sql."
}

Write-Host "Executando validacoes..."
docker compose exec -T db psql `
    -v ON_ERROR_STOP=1 `
    -U postgres `
    -d bd_geografica `
    -f /sql/verificacao.sql

if ($LASTEXITCODE -ne 0) {
    throw "Falha na validacao da base."
}

Write-Host ""
Write-Host "Validacao PostGIS concluida sem erros." -ForegroundColor Green