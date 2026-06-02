<#
.SYNOPSIS
    Sestaví org-plugins/ payload pro řízené nasazení přes MDM (kanál B — filesystem).
.DESCRIPTION
    Pro každý plugin v plugins/ vytvoří kopii do <OutputDir>/<name>/ a doplní version.json.
    Změna verzního stringu ve version.json spustí re-sync při dalším startu Coworku.
    Payload nasadí MDM (např. Intune) do C:\Program Files\Claude\org-plugins\.
.PARAMETER OutputDir
    Výstupní adresář (výchozí <repo>/dist/org-plugins).
.PARAMETER Version
    Volitelné přepsání verze pro všechny pluginy. Jinak: version z plugin.json (+ git short SHA).
.EXAMPLE
    .\tools\Build-OrgPlugins.ps1
.NOTES
    Přesné schéma version.json k ověření proti aktuální verzi Cowork desktop (viz research, R4).
#>
[CmdletBinding()]
param(
    [string]$OutputDir,
    [string]$Version
)

. (Join-Path $PSScriptRoot '_Common.ps1')

$repo = Get-RepoRoot
if (-not $OutputDir) { $OutputDir = Join-Path (Join-Path $repo 'dist') 'org-plugins' }

# Git short SHA (volitelně — pro odlišení verzí mezi commity).
$sha = $null
try {
    $sha = (& git -C $repo rev-parse --short HEAD 2>$null)
    if ($LASTEXITCODE -ne 0) { $sha = $null }
} catch { $sha = $null }

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$count = 0
foreach ($d in Get-PluginDirectories $repo) {
    $name = $d.Name
    $manifestPath = Join-Path (Join-Path $d.FullName '.claude-plugin') 'plugin.json'
    if (-not (Test-Path -LiteralPath $manifestPath)) { Write-WarnLine "Přeskakuji '$name' (chybí plugin.json)."; continue }
    $manifest = Read-JsonFile $manifestPath

    $ver = $Version
    if (-not $ver) {
        $ver = $manifest.version
        if (-not $ver) { $ver = '0.0.0' }
        if ($sha) { $ver = "$ver+$sha" }
    }

    $payload = Join-Path $OutputDir $name
    if (Test-Path -LiteralPath $payload) { Remove-Item -LiteralPath $payload -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $payload | Out-Null

    # Kopíruj top-level položky vč. dotfiles (-Force) — robustní i na Linux runneru.
    foreach ($item in Get-ChildItem -LiteralPath $d.FullName -Force) {
        Copy-Item -LiteralPath $item.FullName -Destination $payload -Recurse -Force
    }

    $versionJson = (@{ version = $ver } | ConvertTo-Json -Compress)
    Write-Utf8NoBom -Path (Join-Path $payload 'version.json') -Content ($versionJson + "`n")

    Write-Ok "org-plugin: $name (version $ver)"
    $count++
}
Write-Info "Hotovo: $count pluginů v $OutputDir"
