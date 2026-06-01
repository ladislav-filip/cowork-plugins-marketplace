# Research a návrh interního marketplace pro Claude Cowork — Fullsys

> **Typ:** Research report + návrh architektury + doporučení.
> **Stav:** Draft k revizi · **Datum:** 2026-06-01 · **Autor:** LF (ladislav.filip@fullsys.cz)
> **Zadání:** [`COWORK_MARKETPLACE_BRIEF.md`](./COWORK_MARKETPLACE_BRIEF.md) · **Pracovní poznámky:** [`RESEARCH_NOTES.md`](./RESEARCH_NOTES.md)
> **Metodika:** Každé klíčové tvrzení je doloženo oficiální dokumentací Anthropic (URL). Co není doloženo, je označeno **„k ověření"**. Žádné reálné credentials — pouze placeholdery.

---

## 1. Shrnutí (TL;DR)

**Co Cowork pro distribuci pluginů vyžaduje (ověřeno):**

- **Plugin má dvě formy.** Vývojová = **adresář** se schématem **identickým s Claude Code** (`.claude-plugin/plugin.json`, `skills/<name>/SKILL.md`, `.mcp.json`). Dodací = **`.plugin` soubor = ZIP archiv** toho adresáře. Premisa z briefu o „`.plugin` ZIP" je tedy správná **pro dodání**, ale obsah uvnitř je týž git-friendly adresář jako u Claude Code — nikoli odlišný formát.
- **Žádný kompilační build** — pluginy jsou „markdown + JSON". „Packaging" = `zip`.
- **Marketplace existuje** a pro organizaci nabízí **tři modely distribuce**: (A) **ZIP upload** do Private Marketplace, (B) **GitHub sync** privátního repa s `marketplace.json`, (C) **filesystem `org-plugins/`** přes managed config (MDM).
- **Podpis ani kontrola integrity pluginů NEEXISTUJÍ** (otevřený feature request [#29729](https://github.com/anthropics/claude-code/issues/29729)). Integrita se řeší nepřímo (privátní repo, `sha` pinning, admin kuratela).
- **Marketplace lze hostovat na privátním GitHub repu** (model „GitHub sync") — Cowork katalog synchronizuje automaticky po merge PR. *(Přímý Azure DevOps git-sync je sporný — [#31256](https://github.com/anthropics/claude-code/issues/31256) — pro Fullsys je však irelevantní: rozhodnuto hostovat vše na GitHubu.)*

**Doporučené řešení pro Fullsys (Windows + enterprise, hostování na GitHubu):**

> **Jeden zdroj pravdy** — privátní **GitHub repo** `cowork-marketplace` (adresářový formát, sdílený s Claude Code) s `.claude-plugin/marketplace.json` → **GitHub Actions** validuje a verzuje (volitelně sestaví `.plugin`/`org-plugins` artefakty) → **primární distribuční kanál = GitHub sync** do Cowork Private Marketplace (auto-sync po merge PR), **sekundárně** `org-plugins/` přes MDM (řízené nasazení) a ZIP upload (fallback). Veškerý odchozí provoz jde výhradně přes **interní MCP servery** (princip *„no direct outbound calls from skills"*), které Cowork governance přímo vynucuje.

---

## 2. Research zjištění (Q1–Q6 se zdroji)

> Primární zdroje: oficiální Anthropic GitHub `anthropics/knowledge-work-plugins`, dokumentace `claude.com/docs/cowork`, `code.claude.com/docs`, Help Center `support.claude.com`. Legenda statusu: ✅ ověřeno (oficiální) · ⚠️ k ověření · ❓ rozpor.

### Q1 — Formát pluginu pro Cowork ✅

- Plugin = **self-contained directory**; dodává se jako **`.plugin` = ZIP** adresáře, který se v Cowork desktop appu přijme tlačítkem (rich preview). Schéma je **sdílené s Claude Code** (doslovná citace ze skillu: *„This schema is shared with Claude Code's plugin system"*).
- **Layout (kebab-case):**

  ```
  plugin-name/
  ├── .claude-plugin/
  │   └── plugin.json        # POVINNÉ: manifest
  ├── skills/                # skills/<name>/SKILL.md (+ references/, examples/, scripts/)
  ├── agents/                # *.md (v Coworku „uncommon")
  ├── .mcp.json              # definice MCP serverů
  └── README.md
  ```
  Komponentní adresáře jsou v **rootu**, nikdy uvnitř `.claude-plugin/`. Legacy `commands/*.md` funguje, ale nové pluginy mají používat `skills/`.
- **Manifest `.claude-plugin/plugin.json` (JSON):** jediné **povinné pole `name`** (kebab-case). Doporučené: `version` (semver, start `0.1.0`), `description`, `author`. Volitelné: `homepage`, `repository`, `license`, `keywords`, custom cesty komponent.

**Zdroje:** [create-cowork-plugin SKILL.md](https://github.com/anthropics/knowledge-work-plugins/blob/main/cowork-plugin-management/skills/create-cowork-plugin/SKILL.md) · [Plugins reference](https://code.claude.com/docs/en/plugins-reference)

### Q2 — Komponenty (Skills, MCP) a rozdíl vs. Claude Code ✅

- **Skills:** `skills/<name>/SKILL.md`, Markdown + YAML frontmatter. Povinné `name` + `description` (3. osoba, trigger fráze), volitelné `metadata`. Progressive disclosure (tělo < 3 000 slov, detaily v `references/`). **Formát identický s Claude Code.**
- **MCP servery:** `.mcp.json`, klíč `mcpServers`. Typy: **stdio** (lokální proces), **SSE** (`type: sse`, `url`), **HTTP** (`type: http`, `url`, `headers`). Expanze `${VAR}` a `${CLAUDE_PLUGIN_ROOT}`. **Formát identický s Claude Code.**
- **Agents** (`agents/*.md`) a **Hooks** (`hooks/hooks.json`) jsou v Coworku „uncommon"/„rare". Cowork UI sjednocuje „commands" i „skills" pod pojem **„Skills"**.
- **Rozdíl vs. Code:** ne ve formátu komponent (ten je sdílený), ale v **cílovém prostředí** (desktop app pro knowledge work) a **dodání** (`.plugin` ZIP + governance přes org settings / managed config).

**Zdroje:** [component-schemas.md](https://github.com/anthropics/knowledge-work-plugins/blob/main/cowork-plugin-management/skills/create-cowork-plugin/references/component-schemas.md) · [Agent Skills overview](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview)

### Q3 — Marketplace / katalog ✅

- Cowork **má** koncept marketplace; default = oficiální Anthropic katalog, lze přidat další.
- **Interní (org) marketplace — tři modely:**

  | Model | Hosting | Poznámka |
  |-------|---------|----------|
  | **A — ZIP upload** (Private Marketplace) | Cowork cloud | ruční, ≤ 50 MB/soubor; „start z Anthropic šablony" |
  | **B — GitHub sync** | **privátní/interní github.com** repo + `marketplace.json` | auto-sync po merge PR (~30 min); *public repos zakázány* |
  | **C — `org-plugins/` (filesystem)** | firemní zařízení (MDM) | mimo claude.ai konzoli; `version.json` triggeruje resync |
- **Formát katalogu `.claude-plugin/marketplace.json`** (sdílený s Code): povinné `name`, `owner` (`{name, email?}`), `plugins[]`. Položka pluginu: povinné `name` + `source`. **`source` typy:** relativní cesta, `github` (`repo`,`ref?`,`sha?`), `url` (git URL), `git-subdir`, `npm`.

**Zdroje:** [Cowork plugins guide](https://claude.com/docs/cowork/guide/plugins) · [Manage Cowork plugins for org](https://support.claude.com/en/articles/13837433-manage-claude-cowork-plugins-for-your-organization) · [Create & distribute a marketplace](https://code.claude.com/docs/en/plugin-marketplaces)

### Q4 — Instalace, distribuce, verzování ✅

- **Instalace (uživatel):** sidebar **Customize → Plugins → Browse plugins → Install**, nebo **upload `.plugin`** souboru.
- **Org instalační preference** (per plugin): `required` (nelze odinstalovat) · `auto_install` · `available` (self-service) · „Not available". Enterprise: skupinová přepsání, pravidlo „most permissive".
- **Update:** Cowork hlídá update z původního marketplace; varuje při lokální editaci. ZIP: nahrání stejného názvu přepíše. GitHub: push + „Update" / auto-sync.
- **Verzování** (resoluce): `version` v `plugin.json` → `version` v položce katalogu → **git commit SHA**. Pro git source lze `version` vynechat (každý commit = nová verze). Release channels stable/latest = dva marketplaces na různé `ref`.

**Zdroje:** [Cowork plugins guide](https://claude.com/docs/cowork/guide/plugins) · [Version resolution](https://code.claude.com/docs/en/plugin-marketplaces)

### Q5 — Build / packaging ✅

- **Žádný build krok** — „markdown + JSON, no code, no infrastructure, no build steps". „Packaging" = ZIP:

  ```bash
  cd /path/to/plugin-dir && zip -r /tmp/plugin-name.plugin . -x "*.DS_Store" \
    && cp /tmp/plugin-name.plugin /path/to/outputs/plugin-name.plugin
  ```
- **Validace:** `claude plugin validate <path> --strict` (CLI/CI), nebo manuální kontrola uvnitř Coworku (existence `plugin.json` s `name` v kebab-case, existující komponentní adresáře, každý skill má `SKILL.md`).
- **Portabilita:** intra-plugin cesty vždy přes `${CLAUDE_PLUGIN_ROOT}`.

**Zdroje:** [create-cowork-plugin SKILL.md (Phase 5)](https://github.com/anthropics/knowledge-work-plugins/blob/main/cowork-plugin-management/skills/create-cowork-plugin/SKILL.md) · [knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins)

### Q6 — Bezpečnost, podpis, oprávnění ✅ / ❓

- **Podpis a integrita: NEEXISTUJÍ nativně** ✅ — pluginy se distribuují bez kryptografického podpisu/ověření; běží s plnými právy uživatele. Otevřený feature request [#29729](https://github.com/anthropics/claude-code/issues/29729). (Podpis `isDesktopExtensionSignatureRequired: true` se týká jen `.mcpb` desktop extensions, ne pluginů.)
- **Governance (Cowork on 3P) — tři vrstvy:**
  - `managedMcpServers` (admin): remote HTTP/SSE nebo local stdio; OAuth; `headersHelper` + `headersHelperTtlSec` (krátkodobé SSO tokeny); **per-tool policy locks** `toolPolicy`: `allow`/`ask`/`blocked`. Uživatel je nemůže odebrat.
  - **Organization plugins** přes filesystem `org-plugins/` (Windows `C:\Program Files\Claude\org-plugins\`); plugin obsahuje `version.json` (změna → resync) a `installationPreference`.
  - **User extensions** přes UI (lze omezit: `isLocalDevMcpEnabled:false`, `isDesktopExtensionEnabled:false`).
- **Integrační hranice = MCP:** *„Any MCP server reachable over HTTPS works"*; uživatelé **nesmí** přidávat vlastní remote MCP servery — jen admin. → Cowork tím přímo vynucuje princip **„no direct outbound calls from skills — use MCP servers"**.
- **❓ Azure DevOps:** dokumentace Code uvádí, že `url` source funguje pro AzDO, ale issue [#31256](https://github.com/anthropics/claude-code/issues/31256) hlásí odmítnutí AzDO URL při `marketplace add` (vyžaduje `.git` suffix). → Pro Fullsys **nespoléhat** na přímý AzDO git source.

**Zdroje:** [Cowork 3P extensions](https://claude.com/docs/cowork/3p/extensions) · [#29729 plugin signing](https://github.com/anthropics/claude-code/issues/29729) · [#31256 Azure DevOps](https://github.com/anthropics/claude-code/issues/31256)

---

## 3. Srovnávací tabulka — Claude Code vs. Claude Cowork

| Dimenze | **Claude Code** (CLI) | **Claude Cowork** (desktop app) |
|---------|------------------------|----------------------------------|
| Cílové prostředí | Vývojářský terminál / IDE | Desktop app pro knowledge work |
| **Zdrojový formát pluginu** | Adresář | **Adresář (totožné schéma)** |
| **Dodací formát** | Git adresář (kopíruje se do cache) | **`.plugin` ZIP** adresáře (přijetí tlačítkem) |
| Manifest | `.claude-plugin/plugin.json` | `.claude-plugin/plugin.json` (totožné) |
| Povinné pole manifestu | `name` | `name` |
| Skills | `skills/<n>/SKILL.md` | `skills/<n>/SKILL.md` (totožné) |
| MCP servery | `.mcp.json` (stdio/SSE/HTTP) | `.mcp.json` (totožné) |
| Agents / Hooks | běžné | „uncommon" / „rare" |
| Katalog/index | `.claude-plugin/marketplace.json` | `marketplace.json` (model B) / Private Marketplace / `org-plugins/` |
| Hosting katalogu | Git (GitHub/GitLab/Bitbucket/URL/npm) | github.com (sync) / Cowork cloud (ZIP) / filesystem (`org-plugins/`) |
| Instalace | `/plugin marketplace add` + `/plugin install` | UI: Customize → Plugins → Install / upload `.plugin` |
| Governance / org správa | `managed-settings.json` (`strictKnownMarketplaces`, `extraKnownMarketplaces`) | Organization settings UI + managed config (`managedMcpServers`, `orgPluginSettings`, `org-plugins/`) |
| Verzování | semver / git SHA | semver / git SHA (totožná logika) |
| Podpis / integrita | ❌ neexistuje ([#29729](https://github.com/anthropics/claude-code/issues/29729)) | ❌ neexistuje (`.mcpb` signing je samostatné) |
| Build / packaging | žádný (git) | žádný kompilační; `zip` → `.plugin` |
| Azure DevOps jako source | ❓ sporné ([#31256](https://github.com/anthropics/claude-code/issues/31256)) | ❌ org GitHub sync vázán na github.com |

**Hlavní dopad rozdílů:** Code a Cowork sdílejí **stejný zdrojový formát i schéma komponent** — liší se jen **vrstva dodání** (`.plugin` ZIP) a **model governance** (Cowork přes org settings / filesystem `org-plugins/`). Pro Fullsys to znamená, že **jeden zdrojový repo** může sloužit oběma světům; rozdíl je jen v build/release a distribučním kanálu.

---

## 4. Návrh architektury — interní Cowork marketplace pro Fullsys

### 4.1 Topologie

```mermaid
flowchart TB
    subgraph SRC["Zdroj pravdy — privatni GitHub repo"]
        REPO["cowork-marketplace repo<br/>.claude-plugin/marketplace.json<br/>plugins/&lt;name&gt;/ — adresare (sdileny format s Claude Code)"]
    end

    subgraph CI["GitHub Actions (CI/CD)"]
        VAL["Validace<br/>claude plugin validate --strict"]
        PKG["Packaging<br/>zip -r name.plugin (artefakt)"]
        VER["Verzovani<br/>semver v plugin.json + tag/SHA"]
    end

    subgraph DELIVERY["Doruceni do Cowork"]
        GHSYNC["Private Marketplace — GitHub sync<br/>PRIMARNI, auto-sync po merge PR"]
        ORGP["org-plugins payload + version.json<br/>MDM — rizene nasazeni"]
        UPLOAD["ZIP upload<br/>fallback"]
    end

    CLIENT["Claude Cowork desktop<br/>Customize → Plugins"]
    MCP["Interni MCP servery (HTTPS)<br/>jedina odchozi hranice"]
    SYS["Fullsys systemy<br/>FIS / BILLING 2.0 / NEXT"]

    REPO --> VAL --> PKG --> VER
    REPO ==> GHSYNC
    VER --> ORGP
    VER --> UPLOAD
    GHSYNC ==> CLIENT
    ORGP --> CLIENT
    UPLOAD --> CLIENT
    CLIENT -. "skills NEvolaji primo" .-> MCP
    MCP --> SYS
```

*(Diagram ověřen validátorem Mermaid — typ `flowchart`, `valid = true`. Plná čára `==>` = primární tok: GitHub sync čte `marketplace.json` přímo ze zdroje pravdy; CI sestavuje artefakty jen pro sekundární kanály `org-plugins/` a ZIP.)*

### 4.2 Struktura zdrojového repo (zdroj pravdy vs. build artefakt)

**Zdroj pravdy** = git repo (adresáře, verzované). **Build artefakt** = `.plugin` ZIP a `org-plugins/` payload (NEverzovat do gitu — vznikají v CI).

```
cowork-marketplace/                       # privatni GitHub repo — ZDROJ PRAVDY
├── .claude-plugin/
│   └── marketplace.json                  # katalog: name, owner, plugins[] (cte GitHub sync)
├── plugins/
│   ├── fis-ucetnictvi/
│   │   ├── .claude-plugin/plugin.json     # name, version (semver), description
│   │   ├── skills/
│   │   │   └── kontrolni-hlaseni/SKILL.md
│   │   ├── .mcp.json                       # odkaz na interní MCP server (HTTPS)
│   │   └── README.md
│   └── next-wms/
│       └── ...
├── .github/
│   └── workflows/
│       └── release.yml                    # GitHub Actions: validate → version → (zip + org-plugins payload)
├── tools/
│   └── build-org-plugins.ps1              # sestavení org-plugins/ payloadu + version.json (sekundarni kanal)
└── README.md
# Artefakty (mimo git, generované v CI):
#   *.plugin (ZIP),  org-plugins/<name>/ (+ version.json)
```

### 4.3 Build & release pipeline (GitHub Actions) — koncept

1. **Trigger:** merge PR do `main` (kontinuálně), tag `vX.Y.Z` pro stabilní release.
2. **Validate:** pro každý plugin `claude plugin validate ./plugins/<name> --strict`; pro katalog `claude plugin validate .`. (Pokud CLI v CI není, ekvivalentní kontrola JSON/struktury skriptem.)
3. **Verze:** semver v `plugin.json` (bump na release) + tag/`sha` pin v katalogu pro produkční kanál; pro pilotní kanál stačí git SHA (každý commit = nová verze).
4. **Publish do kanálů:**
   - **Kanál B (primární — GitHub sync):** žádný build artefakt netřeba — Cowork Private Marketplace čte `marketplace.json` přímo z **privátního GitHub repa** a synchronizuje **automaticky po merge PR** (relativní cesty `./plugins/<name>` se resolvují, protože jde o git-hostovaný marketplace).
   - **Kanál C (sekundární — `org-plugins/`):** `tools/build-org-plugins.ps1` sestaví payload + bumpne `version.json`; **MDM (např. Intune)** ho rozmístí do `C:\Program Files\Claude\org-plugins\`. Pro řízené/povinné nasazení a offline scénáře.
   - **Kanál A (fallback — ZIP upload):** `zip -r <name>.plugin ./plugins/<name>` jako pipeline artifact → ruční nahrání do Private Marketplace (≤ 50 MB).

### 4.4 Migrace obsahu z Claude Code marketplace (koncept)

| Z Claude Code | Do Cowork | Akce |
|---------------|-----------|------|
| `skills/<id>/SKILL.md` | `skills/<id>/SKILL.md` | **Kopie 1:1** (formát shodný) |
| `.mcp.json` | `.mcp.json` | Kopie; ověřit transport (stdio→raději HTTPS/SSE pro desktop) |
| `commands/*.md` | `skills/*/SKILL.md` | Převést na skills (Cowork preferuje skills) |
| `agents/`, `hooks/` | dle potřeby | Revize — v Coworku „uncommon/rare" |
| — | `version.json` | **Doplnit** pro kanál `org-plugins/` |
| — | `CONNECTORS.md` + `~~` placeholdery | **Jen** při externím sdílení (interně netřeba) |

Protože je schéma sdílené, migrace je z velké části **kopie adresáře** + úprava distribučních metadat.

### 4.5 Bezpečnost integrací

- **„No direct outbound calls from skills — use MCP servers":** skills/agenti popisují *workflow*, ale veškerý odchozí provoz vůči Fullsys systémům (FIS/Oracle, BILLING 2.0, NEXT WMS, RabbitMQ) jde **výhradně přes interní MCP servery (HTTPS)**. Cowork to **vynucuje** — uživatel nesmí přidat vlastní remote MCP; servery provisionuje admin (`managedMcpServers` / `org-plugins/.mcp.json`).
- **Credentials:** nikdy v pluginu ani manifestu. Používat env expanzi (`${API_KEY}`) a `headersHelper` pro krátkodobé SSO tokeny (TTL). V dokumentaci/příkladech jen placeholdery: `<API_KEY>`, `<DB_PASSWORD>`, connection string jako `<FIS_ORACLE_CONN>`.
- **Náhrada chybějícího podpisu** (kompenzace [#29729](https://github.com/anthropics/claude-code/issues/29729)): privátní repo + **branch protection** + **signed commits**, **`sha` pinning** v katalogu, hash-pinning na straně procesu, **admin kuratela** a `toolPolicy` locks (`allow`/`ask`/`blocked`), audit logs.
- **Citlivá data:** do pluginů/skills nikdy nevkládat reálná PII, EIC/EAN/POD, čísla smluv, receptury, šarže, mzdy — pouze placeholdery (`customer-12345`, `EIC 27XG000000000001`, `RECIPE-001`). Pro testovací data Bogus s prefixem `Test_`.

---

## 5. Doporučení a další kroky (prioritizováno)

### P1 — Must (hned)
1. **Primární kanál = GitHub sync** privátního repa do Cowork Private Marketplace (auto-sync po merge PR). `org-plugins/` přes MDM jako sekundární (řízené/povinné nasazení), ZIP upload jako fallback.
2. **Založit privátní `cowork-marketplace` repo na GitHubu** jako jediný zdroj pravdy (adresářový formát se sdíleným schématem).
3. **Nastavit governance:** `managedMcpServers` pro interní systémy, `toolPolicy` locks, zákaz uživatelských remote MCP, instalační preference (`required`/`available`).
4. **Audit principu „no direct outbound calls"** u stávajících skills — přesunout veškerý síťový provoz do MCP serverů.

### P2 — Should (krátkodobě)
5. **GitHub Actions workflow** (validate → verze; volitelně zip + `org-plugins/` payload pro sekundární kanály).
6. **Migrace** stávajících Claude Code skills/MCP (z velké části kopie adresáře).
7. **Konvence verzování** (semver + `CHANGELOG.md`) a **release channels** (pilotní vs. produkční skupina přes managed config / dva marketplaces na různé `ref`).
8. **Branch protection + povinné PR review + signed commits** na `main` (kompenzace chybějícího podpisu — viz R1).

### P3 — Could (později)
9. **Kompenzace podpisu:** skript pro hash-pinning / kontrolu integrity `.plugin` před distribucí.
10. **Self-service katalog** (`available`) pro nepovinné pluginy.
11. **Sledovat roadmapu Anthropic:** zejména nativní plugin signing ([#29729](https://github.com/anthropics/claude-code/issues/29729)).

---

## 6. Otevřené otázky a rizika

| # | Riziko / otázka | Dopad | Mitigace / akce | Status |
|---|------------------|-------|-----------------|--------|
| R1 | **Žádný nativní podpis/integrita pluginů** ([#29729](https://github.com/anthropics/claude-code/issues/29729)) | Supply-chain riziko (kompromitovaný katalog → tichá distribuce) | Privátní repo + branch protection + signed commits + `sha` pin + admin kuratela | ✅ ověřeno |
| R2 | ~~Azure DevOps jako přímý git source~~ — **uzavřeno rozhodnutím** | — | Vše hostováno na **privátním GitHubu** → omezení AzDO ([#31256](https://github.com/anthropics/claude-code/issues/31256)) je irelevantní | ✅ vyřešeno |
| R3 | **Cowork je nová platforma** — dokumentace/API se rychle mění | Návrh může zastarat | Verzovat dokument, sledovat changelog Anthropic | ⚠️ |
| R4 | **Přesné schéma managed configu** (`managedMcpServers`, `orgPluginSettings`, `version.json`) na konkrétní verzi Cowork desktop + MDM nástroji Fullsys | Konfigurace nemusí sednout 1:1 | PoC na pilotní skupině, ověřit s aktuální verzí appu | ⚠️ k ověření |
| R5 | **Limit 50 MB** pro ZIP upload | Velké pluginy nepublikovatelné kanálem A | Držet pluginy malé; používat kanál B/C | ✅ ověřeno |
| R6 | Zda **Cowork respektuje `strictKnownMarketplaces`** (Code managed setting) | Nejasná governance allow-listů v Coworku | Spoléhat na Cowork Organization settings / managed config; ověřit | ⚠️ k ověření |
| R7 | Zda Cowork **interně hashuje/ověřuje `.plugin` ZIP** | Nejasná integrita dodacího artefaktu | Ověřit; do té doby vlastní hash-pinning | ⚠️ k ověření |

---

### Použité zdroje (souhrn)

**Oficiální Anthropic:**
- [create-cowork-plugin — SKILL.md](https://github.com/anthropics/knowledge-work-plugins/blob/main/cowork-plugin-management/skills/create-cowork-plugin/SKILL.md) · [component-schemas.md](https://github.com/anthropics/knowledge-work-plugins/blob/main/cowork-plugin-management/skills/create-cowork-plugin/references/component-schemas.md) · [knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins)
- [Cowork — plugins guide](https://claude.com/docs/cowork/guide/plugins) · [Cowork on 3P — extensions](https://claude.com/docs/cowork/3p/extensions)
- [Help Center — Manage Cowork plugins for org](https://support.claude.com/en/articles/13837433-manage-claude-cowork-plugins-for-your-organization) · [Use plugins in Claude](https://support.claude.com/en/articles/13837440-use-plugins-in-claude)
- [Claude Code — Plugins reference](https://code.claude.com/docs/en/plugins-reference) · [Create & distribute a marketplace](https://code.claude.com/docs/en/plugin-marketplaces) · [Agent Skills overview](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview)
- Issue tracker: [#29729 plugin signing](https://github.com/anthropics/claude-code/issues/29729) · [#31256 Azure DevOps git URLs](https://github.com/anthropics/claude-code/issues/31256)

**Komunitní/sekundární** (pouze kontext, ne zdroj faktů): blogy o Cowork enterprise security (General Analysis, Repello AI, Harmonic Security), claudecowork.im, systemprompt.io.
