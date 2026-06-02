# cowork-plugin-creator

Plugin pro Claude Cowork, který obsahuje **skills a postupy pro tvorbu vlastních Cowork pluginů**
na Windows (PowerShell). Schéma pluginu je sdílené s Claude Code.

## Skills

| Skill | Účel | Trigger (příklady) |
|-------|------|--------------------|
| `create-cowork-plugin` | Založení nového pluginu (struktura, manifest, skills, MCP) | „vytvořit cowork plugin", „scaffold a new plugin" |
| `validate-cowork-plugin` | Validace pluginu a katalogu před publikací | „zvalidovat plugin", „check a plugin" |
| `package-cowork-plugin` | Distribuce: GitHub sync / `org-plugins/` (MDM) / `.plugin` ZIP | „zabalit plugin", „build a .plugin file" |

## Použití v repozitáři

Skripty v `tools/` (kořen repozitáře) implementují automatizaci, na kterou skills odkazují:

```powershell
.\tools\New-CoworkPlugin.ps1 -Name "muj-plugin" -Description "..." -SkillName "muj-skill"
.\tools\Test-CoworkPlugin.ps1 -Path .\plugins\muj-plugin
.\tools\Build-CoworkPlugin.ps1 -Path .\plugins\muj-plugin
```

## Bezpečnost

- **„No direct outbound calls from skills — use MCP servers."** Veškerý odchozí provoz jde přes
  interní MCP server (HTTPS), nikdy přímo ze skillu.
- Žádné credentials v repu — pouze `${ENV_VAR}` expanze a placeholdery.
- Žádná reálná citlivá data Fullsys (PII, EIC/EAN/POD, smlouvy, receptury, šarže, mzdy).

Detaily viz [`COWORK_MARKETPLACE_RESEARCH.md`](../../COWORK_MARKETPLACE_RESEARCH.md) v kořeni repozitáře.
