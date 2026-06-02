# tools/_Common.ps1
# Sdílené pomocné funkce pro nástroje interního Cowork marketplace Fullsys.
# Kompatibilní s Windows PowerShell 5.1 i PowerShell 7 (pwsh / Linux runner v CI).

$ErrorActionPreference = 'Stop'

# --- Výpis do konzole (nezasahuje do built-in Write-Error / Write-Warning) ---
function Write-Info     { param([string]$Message) Write-Host $Message -ForegroundColor Cyan }
function Write-Ok       { param([string]$Message) Write-Host $Message -ForegroundColor Green }
function Write-WarnLine  { param([string]$Message) Write-Host $Message -ForegroundColor Yellow }
function Write-ErrLine  { param([string]$Message) Write-Host $Message -ForegroundColor Red }

# --- Cesty ---
function Get-RepoRoot {
    # _Common.ps1 leží v <repo>/tools — kořen repozitáře je o úroveň výš.
    return (Split-Path -Parent $PSScriptRoot)
}

# --- Validace názvů ---
function Test-KebabCase {
    param([string]$Value)
    if ([string]::IsNullOrWhiteSpace($Value)) { return $false }
    return ($Value -cmatch '^[a-z0-9]+(-[a-z0-9]+)*$')
}

# --- JSON / soubory ---
function Read-JsonFile {
    param([Parameter(Mandatory)][string]$Path)
    $raw = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    # Odstraň případný BOM — ConvertFrom-Json by jinak v PS 5.1 mohl selhat.
    $raw = $raw -replace '^﻿', ''
    return ($raw | ConvertFrom-Json)
}

function Write-Utf8NoBom {
    param([Parameter(Mandatory)][string]$Path, [Parameter(Mandatory)][string]$Content)
    $dir = Split-Path -Parent $Path
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $enc)
}

function Get-PluginDirectories {
    param([string]$RepoRoot = (Get-RepoRoot))
    $pluginsRoot = Join-Path $RepoRoot 'plugins'
    if (-not (Test-Path -LiteralPath $pluginsRoot)) { return @() }
    return @(Get-ChildItem -LiteralPath $pluginsRoot -Directory)
}

# Vytáhne hodnotu pole z YAML frontmatteru SKILL.md (jednoduchý scan, ne plný YAML parser).
function Get-FrontmatterField {
    param([Parameter(Mandatory)][string]$MdPath, [Parameter(Mandatory)][string]$Field)
    $lines = @(Get-Content -LiteralPath $MdPath -Encoding UTF8)
    if ($lines.Count -lt 2 -or $lines[0].Trim() -ne '---') { return $null }
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq '---') { break }
        $pattern = '^\s*' + [regex]::Escape($Field) + '\s*:\s*(.*)$'
        $m = [regex]::Match($lines[$i], $pattern)
        if ($m.Success) { return $m.Groups[1].Value.Trim() }
    }
    return $null
}

# Zazipuje OBSAH adresáře pluginu do ZIP (.plugin) s normalizovanými cestami ('/').
# Funguje na PS 5.1 i pwsh 7 (Compress-Archive v PS 5.1 chybně píše zpětná lomítka).
function Compress-PluginDir {
    param(
        [Parameter(Mandatory)][string]$SourceDir,
        [Parameter(Mandatory)][string]$DestinationZip
    )
    Add-Type -AssemblyName System.IO.Compression | Out-Null
    Add-Type -AssemblyName System.IO.Compression.FileSystem | Out-Null
    if (Test-Path -LiteralPath $DestinationZip) { Remove-Item -LiteralPath $DestinationZip -Force }
    $src = (Resolve-Path -LiteralPath $SourceDir).Path
    $prefixLen = $src.Length
    $files = @(Get-ChildItem -LiteralPath $src -Recurse -File -Force)
    $zip = [System.IO.Compression.ZipFile]::Open($DestinationZip, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($f in $files) {
            $rel = $f.FullName.Substring($prefixLen).TrimStart('\', '/') -replace '\\', '/'
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $rel) | Out-Null
        }
    } finally {
        $zip.Dispose()
    }
    return $files.Count
}

# =====================================================================
#  Validace — funkce plní předané kolekce (List[string]); nevolají exit,
#  aby je mohl bezpečně použít i Build-CoworkPlugin.ps1.
# =====================================================================

function Test-CoworkPluginDir {
    param(
        [Parameter(Mandatory)][string]$PluginDir,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Warnings
    )
    $name = Split-Path -Leaf $PluginDir
    Write-Info "Validuji plugin: $name"

    $manifestPath = Join-Path (Join-Path $PluginDir '.claude-plugin') 'plugin.json'
    if (-not (Test-Path -LiteralPath $manifestPath)) {
        $Errors.Add("[$name] chybí .claude-plugin/plugin.json"); return
    }
    try { $manifest = Read-JsonFile $manifestPath }
    catch { $Errors.Add("[$name] plugin.json není validní JSON: $($_.Exception.Message)"); return }

    if (-not $manifest.name) {
        $Errors.Add("[$name] plugin.json: chybí povinné pole 'name'")
    } elseif (-not (Test-KebabCase $manifest.name)) {
        $Errors.Add("[$name] plugin.json: 'name' není kebab-case: '$($manifest.name)'")
    } elseif ($manifest.name -ne $name) {
        $Warnings.Add("[$name] 'name' v manifestu ('$($manifest.name)') neodpovídá názvu adresáře")
    }

    # Komponentní adresáře nesmí být uvnitř .claude-plugin/
    foreach ($bad in @('skills', 'agents', 'commands', 'hooks')) {
        $badPath = Join-Path (Join-Path $PluginDir '.claude-plugin') $bad
        if (Test-Path -LiteralPath $badPath) {
            $Errors.Add("[$name] '$bad/' nesmí být uvnitř .claude-plugin/ (patří do rootu pluginu)")
        }
    }

    # Skills
    $skillsDir = Join-Path $PluginDir 'skills'
    if (Test-Path -LiteralPath $skillsDir) {
        foreach ($sk in Get-ChildItem -LiteralPath $skillsDir -Directory) {
            $skillMd = Join-Path $sk.FullName 'SKILL.md'
            if (-not (Test-Path -LiteralPath $skillMd)) {
                $Errors.Add("[$name] skill '$($sk.Name)' nemá SKILL.md"); continue
            }
            $skName = Get-FrontmatterField -MdPath $skillMd -Field 'name'
            $skDesc = Get-FrontmatterField -MdPath $skillMd -Field 'description'
            if (-not $skName) {
                $Errors.Add("[$name/$($sk.Name)] SKILL.md frontmatter: chybí 'name'")
            } elseif ($skName -ne $sk.Name) {
                $Errors.Add("[$name/$($sk.Name)] 'name' ('$skName') neodpovídá názvu adresáře skillu")
            }
            if (-not $skDesc) {
                $Errors.Add("[$name/$($sk.Name)] SKILL.md frontmatter: chybí 'description'")
            }
        }
    }

    # .mcp.json
    $mcpPath = Join-Path $PluginDir '.mcp.json'
    if (Test-Path -LiteralPath $mcpPath) {
        $mcp = $null
        try { $mcp = Read-JsonFile $mcpPath }
        catch { $Errors.Add("[$name] .mcp.json není validní JSON: $($_.Exception.Message)") }
        if ($mcp -and -not $mcp.mcpServers) {
            $Warnings.Add("[$name] .mcp.json nemá klíč 'mcpServers'")
        }
        $mcpRaw = Get-Content -LiteralPath $mcpPath -Raw -Encoding UTF8
        if ($mcpRaw -match '(?i)(password|secret|api[_-]?key|token)\s*[:=]\s*"(?!\$\{)[^"]{6,}"') {
            $Warnings.Add('[' + $name + '] .mcp.json: možný credential natvrdo — použij ${ENV_VAR}')
        }
    }
}

function Test-CoworkMarketplace {
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Errors,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Warnings,
        [string]$RepoRoot = (Get-RepoRoot)
    )
    $mpPath = Join-Path (Join-Path $RepoRoot '.claude-plugin') 'marketplace.json'
    Write-Info 'Validuji katalog: .claude-plugin/marketplace.json'
    if (-not (Test-Path -LiteralPath $mpPath)) { $Errors.Add('chybí .claude-plugin/marketplace.json'); return }
    try { $mp = Read-JsonFile $mpPath }
    catch { $Errors.Add("marketplace.json není validní JSON: $($_.Exception.Message)"); return }

    if (-not $mp.name) { $Errors.Add("marketplace.json: chybí 'name'") }
    elseif (-not (Test-KebabCase $mp.name)) { $Errors.Add("marketplace.json: 'name' není kebab-case: '$($mp.name)'") }
    if (-not $mp.owner -or -not $mp.owner.name) { $Errors.Add("marketplace.json: chybí 'owner.name'") }
    if (-not $mp.plugins) { $Errors.Add("marketplace.json: chybí 'plugins[]'"); return }

    foreach ($p in $mp.plugins) {
        if (-not $p.name) { $Errors.Add('marketplace.json: položka pluginu bez "name"'); continue }
        if (-not $p.source) { $Errors.Add("marketplace.json: plugin '$($p.name)' nemá 'source'"); continue }
        if ($p.source -is [string]) {
            if ($p.source -match '\.\.') {
                $Errors.Add("marketplace.json: '$($p.name)' source obsahuje '..': $($p.source)")
            } elseif ($p.source.StartsWith('./')) {
                $rel = $p.source.Substring(2) -replace '/', [System.IO.Path]::DirectorySeparatorChar
                $resolved = Join-Path $RepoRoot $rel
                if (-not (Test-Path -LiteralPath $resolved)) {
                    $Errors.Add("marketplace.json: '$($p.name)' source neexistuje: $($p.source)")
                }
            }
        }
    }
}
