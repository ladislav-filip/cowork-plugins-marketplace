<#
.SYNOPSIS
    Validuje plugin(y) pro Claude Cowork a katalog marketplace.json.
.DESCRIPTION
    Bez kompilace — kontrola struktury, manifestu, skills, .mcp.json a katalogu.
    Vrací exit kód 1 při nálezu chyby (vhodné pro CI). Varování exit kód neovlivní.
.PARAMETER Path
    Cesta k jednomu adresáři pluginu. Pokud není uvedena (ani -All), validují se všechny.
.PARAMETER All
    Validuje všechny pluginy v plugins/ a navíc katalog .claude-plugin/marketplace.json.
.EXAMPLE
    .\tools\Test-CoworkPlugin.ps1 -Path .\plugins\fis-helper
.EXAMPLE
    .\tools\Test-CoworkPlugin.ps1 -All
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$Path,
    [switch]$All
)

. (Join-Path $PSScriptRoot '_Common.ps1')

$errors   = New-Object 'System.Collections.Generic.List[string]'
$warnings = New-Object 'System.Collections.Generic.List[string]'

if ($Path) {
    $resolved = (Resolve-Path -LiteralPath $Path).Path
    Test-CoworkPluginDir -PluginDir $resolved -Errors $errors -Warnings $warnings
} else {
    # Výchozí chování i -All: katalog + všechny pluginy.
    Test-CoworkMarketplace -Errors $errors -Warnings $warnings
    foreach ($d in Get-PluginDirectories) {
        Test-CoworkPluginDir -PluginDir $d.FullName -Errors $errors -Warnings $warnings
    }
}

Write-Host ''
foreach ($w in $warnings) { Write-WarnLine "VAROVÁNÍ: $w" }
foreach ($e in $errors)   { Write-ErrLine  "CHYBA: $e" }

if ($errors.Count -gt 0) {
    Write-ErrLine ('Validace SELHALA: {0} chyb, {1} varování.' -f $errors.Count, $warnings.Count)
    exit 1
}
Write-Ok ('Validace OK: 0 chyb, {0} varování.' -f $warnings.Count)
exit 0
