<#
.SYNOPSIS
    Vytvoří nový plugin pro Claude Cowork ze šablony templates/plugin-template.
.DESCRIPTION
    Zkopíruje šablonu do plugins/<Name>, doplní metadata (token replacement) a přejmenuje
    ukázkový skill. Plugin pak zaregistruj do .claude-plugin/marketplace.json a zvaliduj.
.PARAMETER Name
    Název pluginu v kebab-case (zároveň název adresáře).
.PARAMETER Description
    Krátký popis účelu pluginu.
.PARAMETER Author
    Autor (výchozí "Fullsys").
.PARAMETER SkillName
    Název prvního skillu v kebab-case (výchozí "example-skill").
.PARAMETER Force
    Přepíše existující adresář pluginu.
.EXAMPLE
    .\tools\New-CoworkPlugin.ps1 -Name "billing-helper" -Description "Pomocník pro BILLING 2.0." -SkillName "fakturace"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)][string]$Name,
    [string]$Description = 'Krátký popis účelu pluginu.',
    [string]$Author = 'Fullsys',
    [string]$SkillName,
    [switch]$Force
)

. (Join-Path $PSScriptRoot '_Common.ps1')

if (-not (Test-KebabCase $Name)) { Write-ErrLine "Název pluginu musí být kebab-case: '$Name'"; exit 1 }
if ($SkillName -and -not (Test-KebabCase $SkillName)) { Write-ErrLine "Název skillu musí být kebab-case: '$SkillName'"; exit 1 }
if (-not $SkillName) { $SkillName = 'example-skill' }

$repo     = Get-RepoRoot
$template = Join-Path (Join-Path $repo 'templates') 'plugin-template'
$target   = Join-Path (Join-Path $repo 'plugins') $Name

if (-not (Test-Path -LiteralPath $template)) { Write-ErrLine "Šablona nenalezena: $template"; exit 1 }
if (Test-Path -LiteralPath $target) {
    if (-not $Force) { Write-ErrLine "Plugin už existuje: $target (použij -Force pro přepsání)"; exit 1 }
    Remove-Item -LiteralPath $target -Recurse -Force
}

Write-Info "Vytvářím plugin '$Name' ze šablony..."
Copy-Item -LiteralPath $template -Destination $target -Recurse -Force

# Přejmenuj ukázkový skill, pokud byl zadán jiný název.
$exampleSkill = Join-Path (Join-Path $target 'skills') 'example-skill'
if ((Test-Path -LiteralPath $exampleSkill) -and ($SkillName -ne 'example-skill')) {
    Rename-Item -LiteralPath $exampleSkill -NewName $SkillName
}

# Nahraď tokeny ve všech textových souborech (vč. dotfiles jako .mcp.json).
$tokens = @{
    '{{PLUGIN_NAME}}'        = $Name
    '{{PLUGIN_DESCRIPTION}}' = $Description
    '{{PLUGIN_AUTHOR}}'      = $Author
    '{{SKILL_NAME}}'         = $SkillName
}
$files = Get-ChildItem -LiteralPath $target -Recurse -File -Force | Where-Object { $_.Extension -in '.json', '.md' }
foreach ($f in $files) {
    $content = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8
    foreach ($k in $tokens.Keys) { $content = $content.Replace($k, $tokens[$k]) }
    Write-Utf8NoBom -Path $f.FullName -Content $content
}

Write-Ok "Hotovo: $target"
Write-Host ''
Write-Info 'Další kroky:'
Write-Host "  1. Doplň skill v: plugins/$Name/skills/$SkillName/SKILL.md"
Write-Host '  2. Uprav .mcp.json (nebo odstraň, pokud plugin nepotřebuje MCP)'
Write-Host '  3. Zaregistruj plugin do .claude-plugin/marketplace.json (name + source)'
Write-Host "  4. Zvaliduj: .\tools\Test-CoworkPlugin.ps1 -Path .\plugins\$Name"
