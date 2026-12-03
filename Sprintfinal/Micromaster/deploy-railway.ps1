# Redeploy MICROMASTER to Railway (without the Railway CLI)
#
# The Railway CLI binary is blocked by Windows Application Control on this
# machine, so this script uses Railway's official upload API directly.
#
# Usage (PowerShell):
#   $env:RAILWAY_API_TOKEN="rlwy_..."      # workspace token
#   .\deploy-railway.ps1                   # deploy backend + frontend + portal
#   .\deploy-railway.ps1 -Service backend  # deploy only one service

param(
    [string]$Token = $env:RAILWAY_API_TOKEN,
    [ValidateSet("all", "backend", "frontend", "portal")]
    [string]$Service = "all"
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($Token)) {
    throw "Falta RAILWAY_API_TOKEN. Ejecuta: `$env:RAILWAY_API_TOKEN='rlwy_...'"
}

$ProjectId     = "5af00831-109d-4ef3-ace0-f5e98c0dd4ea"
$EnvironmentId = "0832116a-972a-41f2-9215-4a11692de19b"

$Services = @{
    backend  = @{ Id = "3580acac-f691-4988-bcdf-77f359e44d1c"; Path = "$PSScriptRoot\backend" }
    frontend = @{ Id = "2491db59-dbd7-4b92-aa7f-f60e613693c5"; Path = "$PSScriptRoot\frontend" }
    portal   = @{ Id = "5fab03f6-f8b4-427e-9721-e0a543d0e93c"; Path = "$PSScriptRoot\portal-clientes" }
}

$Excludes = @(
    "--exclude=./vendor",
    "--exclude=./node_modules",
    "--exclude=./dist",
    "--exclude=./.env",
    "--exclude=./.env.local",
    "--exclude=./.git",
    "--exclude=./storage/logs",
    "--exclude=./storage/framework",
    "--exclude=./bootstrap/cache"
)

$Targets = if ($Service -eq "all") { @("backend", "frontend", "portal") } else { @($Service) }
$TempDir = Join-Path $env:TEMP "micromaster-railway"
New-Item -ItemType Directory -Force $TempDir | Out-Null

foreach ($name in $Targets) {
    $svc = $Services[$name]
    $archive = Join-Path $TempDir "$name.tgz"

    Write-Host "==> Empaquetando $name..."
    & tar -czf $archive -C $svc.Path @Excludes .
    if ($LASTEXITCODE -ne 0) { throw "tar fallo para $name" }

    $url = "https://backboard.railway.com/project/$ProjectId/environment/$EnvironmentId/up?serviceId=$($svc.Id)&message=$name-$(Get-Date -Format 'yyyyMMdd-HHmmss')"

    Write-Host "==> Subiendo $name a Railway..."
    $response = & curl.exe -sS -X POST $url `
        -H "Authorization: Bearer $Token" `
        -H "Content-Type: application/gzip" `
        --data-binary "@$archive"

    if ($LASTEXITCODE -ne 0) { throw "curl fallo para $name" }
    Write-Host $response
}

Write-Host ""
Write-Host "Listo. Sigue el estado en https://railway.com/project/$ProjectId"
