# {{PLUGIN_NAME}}

{{PLUGIN_DESCRIPTION}}

## Obsah

- `skills/` — skills pluginu (`skills/<name>/SKILL.md`).
- `.mcp.json` — definice MCP serverů (odchozí hranice; uprav nebo odstraň dle potřeby).

## Bezpečnost

> **„No direct outbound calls from skills — use MCP servers."**

Žádné credentials v repu — pouze `${ENV_VAR}` expanze a placeholdery. Žádná reálná citlivá data Fullsys.

---

> Vygenerováno z `templates/plugin-template` skriptem `tools/New-CoworkPlugin.ps1`.
> Po vytvoření: zaregistruj plugin do `.claude-plugin/marketplace.json`, zvaliduj
> (`tools/Test-CoworkPlugin.ps1`) a otevři PR.
