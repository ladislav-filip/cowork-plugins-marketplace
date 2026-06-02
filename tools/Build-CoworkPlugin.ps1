<#
.SYNOPSIS
    Zabalí adresář pluginu do souboru .plugin (ZIP) — fallback kanál (ruční ZIP upload).
.DESCRIPTION
    Nejprve plugin zvaliduje (lze přeskočit -SkipValidate), pak vytvoří ZIP v dočasné složce
    a teprve výsledek zkopíruje do výstupního adresáře pod názvem <name>.plugin. Obsah pluginu
    je v kořeni archivu (.claude-plugin/, skills/, .mcp.json), ne zabalený v podsložce.
.PARAMETER Path
    Cesta k adresáři pluginu.
.PARAMETER OutputDir
    Výstupní adresář (výchozí <repo>/dist).
.PARAMETER SkipValidate
    Přeskočí validaci před balením.
.EXAMPLE
    .\tools\Build-CoworkPlugin.ps1 -Path .\plugins\fis-helper
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)][string]$Path,
    [string]$OutputDir,
    [switch]$SkipValidate
)

. (Join-Path $PSScriptRoot '_Common.ps1')

$repo = Get-RepoRoot
if (-not $OutputDir) { $OutputDir = Join-Path $repo 'dist' }
$pluginDir = (Resolve-Path -LiteralPath $Path).Path

$manifestPath = Join-Path (Join-Path $pluginDir '.claude-plugin') 'plugin.json'
if (-not (Test-Path -LiteralPath $manifestPath)) { Write-ErrLine "Není to plugin (chybí .claude-plugin/plugin.json): $pluginDir"; exit 1 }
$manifest = Read-JsonFile $manifestPath
$name = $manifest.name
if (-not $name) { Write-ErrLine 'plugin.json nemá pole "name".'; exit 1 }

if (-not $SkipValidate) {
    $errors   = New-Object 'System.Collections.Generic.List[string]'
    $warnings = New-Object 'System.Collections.Generic.List[string]'
    Test-CoworkPluginDir -PluginDir $pluginDir -Errors $errors -Warnings $warnings
    foreach ($w in $warnings) { Write-WarnLine "VAROVÁNÍ: $w" }
    foreach ($e in $errors)   { Write-ErrLine  "CHYBA: $e" }
    if ($errors.Count -gt 0) { Write-ErrLine 'Validace selhala — balení přerušeno.'; exit 1 }
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("$name-" + [guid]::NewGuid().ToString('N') + '.zip')
if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force }

Write-Info "Balím '$name' (dočasně $tmp)..."
$fileCount = Compress-PluginDir -SourceDir $pluginDir -DestinationZip $tmp
if ($fileCount -eq 0) { Write-ErrLine "Plugin je prázdný: $pluginDir"; Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue; exit 1 }

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$dest = Join-Path $OutputDir "$name.plugin"
if (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest -Force }
Move-Item -LiteralPath $tmp -Destination $dest -Force

$sizeMb = [math]::Round((Get-Item -LiteralPath $dest).Length / 1MB, 2)
Write-Ok "Hotovo: $dest ($sizeMb MB)"
if ($sizeMb -gt 50) { Write-WarnLine 'Soubor přesahuje 50 MB — limit pro ZIP upload do Private Marketplace.' }
