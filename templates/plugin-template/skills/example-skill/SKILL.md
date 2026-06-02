---
name: {{SKILL_NAME}}
description: >
  This skill should be used when the user asks to "...". Nahraď tento popis konkrétními
  trigger frázemi v uvozovkách, ve 3. osobě (např. "This skill should be used when the
  user wants to ...").
metadata:
  version: "0.1.0"
  author: "{{PLUGIN_AUTHOR}}"
---

# {{SKILL_NAME}}

Stručně popiš, co skill dělá a kdy se má spustit. Tělo drž do ~2 000 slov; rozsáhlé detaily
přesuň do `references/`.

## Kdy použít

Popiš situace, kdy je skill relevantní.

## Postup

1. Krok jedna.
2. Krok dva.

## Bezpečnostní hranice

> **„No direct outbound calls from skills — use MCP servers."**
> Veškerý odchozí provoz jde přes interní MCP server (HTTPS) definovaný v `.mcp.json`,
> nikdy přímo ze skillu. Cesty uvnitř pluginu přes `${CLAUDE_PLUGIN_ROOT}`.

## Citlivá data

Ve výstupech nikdy reálná PII / EIC / EAN / POD / čísla smluv / receptury / šarže / mzdy —
pouze placeholdery (`customer-12345`, `EIC 27XG000000000001`, `RECIPE-001`, `user@example.com`).
