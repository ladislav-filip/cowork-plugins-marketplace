---
name: validate-cowork-plugin
description: >
  This skill should be used when the user wants to "validate a Cowork plugin",
  "check a plugin", "zvalidovat plugin", or verify that a plugin and the marketplace
  catalog are correct before packaging or publishing. Covers automated PowerShell
  validation and the manual checklist.
metadata:
  version: "0.1.0"
  author: "Fullsys"
---

# Validace pluginu pro Claude Cowork

Cowork pluginy nemají kompilační build — validace je kontrola struktury, manifestu a metadat
**před** zabalením a publikací. Cowork ani Claude Code nemají podpis pluginů, takže validace +
review v PR jsou hlavní pojistka kvality.

## Kdy použít

Před zabalením (`package-cowork-plugin`), před merge PR do `main`, nebo při ladění toho, proč
se plugin v Coworku nenačte.

## Automatická validace (Windows / PowerShell)

```powershell
# Jeden plugin:
.\tools\Test-CoworkPlugin.ps1 -Path .\plugins\muj-plugin

# Všechny pluginy + katalog marketplace.json (stejné jako v CI):
.\tools\Test-CoworkPlugin.ps1 -All
```

Skript vrací nenulový exit kód při chybě (vhodné pro GitHub Actions). Pokud máš nainstalované
Claude Code CLI, lze doplnit oficiální kontrolu:

```powershell
claude plugin validate .\plugins\muj-plugin --strict
```

## Manuální checklist

**Manifest `.claude-plugin/plugin.json`:**
- [ ] existuje a je **validní JSON**
- [ ] má pole `name` v **kebab-case** (malá písmena, číslice, pomlčky)
- [ ] `name` odpovídá názvu adresáře pluginu (konvence)
- [ ] `version` je semver (doporučeno)

**Skills (`skills/<name>/SKILL.md`):**
- [ ] každý podadresář ve `skills/` obsahuje `SKILL.md`
- [ ] frontmatter má **`name`** a **`description`**
- [ ] `name` ve frontmatteru **odpovídá názvu adresáře** skillu
- [ ] `description` je v 3. osobě s trigger frázemi v uvozovkách
- [ ] tělo do ~2 000 slov; rozsáhlé detaily v `references/`

**MCP (`.mcp.json`, je-li přítomen):**
- [ ] validní JSON s klíčem `mcpServers`
- [ ] remote servery přes **HTTPS**, cesty přes `${CLAUDE_PLUGIN_ROOT}`
- [ ] **žádné credentials natvrdo** — jen `${ENV_VAR}` expanze

**Katalog `.claude-plugin/marketplace.json`:**
- [ ] má `name`, `owner.name`, pole `plugins[]`
- [ ] každá položka má `name` + `source`; relativní `source` začíná `./` a cesta existuje

**Bezpečnost dat Fullsys:**
- [ ] nikde reálná PII / EIC / EAN / POD / čísla smluv / receptury / šarže / mzdy — jen placeholdery
- [ ] žádné connection stringy, tokeny ani klíče v souborech

## Časté chyby

- Komponentní adresář (`skills/`) omylem uvnitř `.claude-plugin/` → musí být v rootu.
- Nesoulad `name` skillu a názvu adresáře → Cowork skill nenačte.
- `marketplace.json` se `source` mimo repo (`..`) nebo bez `./` → odmítnuto.
