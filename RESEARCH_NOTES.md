# RESEARCH_NOTES.md — pracovní poznámky k researche (Cowork marketplace)

> **Pracovní artefakt** k [`PLAN.md`](./PLAN.md) / [`COWORK_MARKETPLACE_BRIEF.md`](./COWORK_MARKETPLACE_BRIEF.md).
> Sem se kumulují zjištění a zdroje napříč fázemi 1–6; finální dokument vznikne ve fázích 7–8.
> Jazyk: čeština (tech. termíny anglicky). Žádné reálné credentials — pouze placeholdery.

---

## Výstup Fáze 1 — Příprava, scope a metodika researche

**Status fáze:** ✅ Hotovo · **Datum:** 2026-06-01

---

### 1.1 Checklist research otázek (z briefu, sekce 3)

Každé pozdější zjištění se mapuje na jednu z těchto otázek:

| # | Otázka | Řeší fáze | Status |
|---|--------|-----------|--------|
| Q1 | **Formát pluginu** — vypadá balíček jako `.plugin` ZIP? Struktura uvnitř, manifest, povinná pole. | 2 | ✅ ověřeno (F2) |
| Q2 | **Komponenty** — podporuje Cowork plugin Skills a MCP servery? V jakém formátu? Rozdíl vs. Code (`SKILL.md`, `.mcp.json`). | 3 | 🟡 z větší části zachyceno ve F2 |
| Q3 | **Marketplace/katalog** — existuje index? Jak se publikuje a konzumuje? Hosting (Git/HTTP/registry/file share). | 4 | ✅ ověřeno (F4) |
| Q4 | **Instalace a distribuce** — jak uživatel plugin najde a nainstaluje? Update a verzování. | 4 | ✅ ověřeno (F4) |
| Q5 | **Build/packaging** — jak se balíček sestavuje (manuál/CLI/CI)? Požadavky na obsah a strukturu. | 2 | ✅ ověřeno (F2) |
| Q6 | **Bezpečnost a podpis** — podporuje/vyžaduje Cowork podpis, kontrolu integrity, oprávnění (permissions)? | 5 | ✅ ověřeno (F5); plugin signing NEEXISTUJE (issue #29729) |
| Q7 | **Rozdíly Code vs. Cowork** — srovnávací tabulka (distribuce, manifest, komponenty, instalace, verzování). | 6 | ☐ otevřeno |

---

### 1.2 Seznam kandidátních zdrojů (ověřeno, že existují — orientačně 2026-06-01)

> Existenci zdrojů jsem ověřil přes `WebSearch`. **Obsah jsem zatím nevytěžoval** —
> faktické vytěžení a citace přesných pasáží proběhne ve fázích 2–5 přes `WebFetch`.

**A) Primární — oficiální Anthropic (zdroj pravdy):**

| Zdroj | URL | Co od něj čekám ověřit | Priorita |
|-------|-----|------------------------|----------|
| Plugins for Claude Code and Cowork (Anthropic) | `https://claude.com/plugins` | rozcestník, vztah Code↔Cowork pluginů | Q1, Q2, Q7 |
| Use plugins in Claude (Help Center) | `https://support.claude.com/en/articles/13837440-use-plugins-in-claude` | instalace/použití pluginů v Claude (Cowork) | Q4 |
| Manage Cowork plugins for your organization (Help Center) | `https://support.claude.com/en/articles/13837433-manage-claude-cowork-plugins-for-your-organization` | **interní/firemní** distribuce, org správa, oprávnění | Q3, Q4, Q6 |
| knowledge-work-plugins (GitHub, Anthropic) | `https://github.com/anthropics/knowledge-work-plugins` | reálná struktura Cowork pluginu, manifest, skills/MCP | Q1, Q2, Q5 |
| Create and distribute a plugin marketplace (Claude Code Docs) | `https://code.claude.com/docs/en/plugin-marketplaces` | formát `marketplace.json`, model katalogu (Code, srovnání) | Q3, Q7 |
| Discover and install prebuilt plugins through marketplaces (Code Docs) | `https://code.claude.com/docs/en/discover-plugins` | instalační tok, přidání marketplace | Q4 |
| claude-plugins-official (GitHub, Anthropic) | `https://github.com/anthropics/claude-plugins-official` | referenční oficiální katalog Code | Q3, Q7 |
| Příklad `marketplace.json` (anthropics/claude-code) | `https://github.com/anthropics/claude-code/blob/main/.claude-plugin/marketplace.json` | konkrétní pole indexu (Code) | Q3, Q7 |
| Agent Skills — overview (platform docs) | `https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview` | formát `SKILL.md`, povinná pole, progressive disclosure | Q2 |
| anthropics/skills (GitHub) | `https://github.com/anthropics/skills` | reálné příklady skills | Q2 |
| Anthropic engineering — Agent Skills | `https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills` | koncept skills, doporučení | Q2 |

**B) Doplňkové — k ověření formátu MCP / Agent SDK:**

- `context7` (resolve-library-id → query-docs) pro aktuální MCP / Agent SDK / plugin dokumentaci.
- Model Context Protocol dokumentace (oficiální) — formát MCP serveru, transporty (stdio/HTTP). *(URL doplnit ve fázi 3.)*

**C) Sekundární — komunitní / média (jen indikace, NIKDY jako jediný zdroj, vždy označit):**

- `https://claudecowork.im/blog/claude-cowork-plugins-complete-guide`
- `https://www.eesel.ai/blog/claude-cowork-plugin`
- `https://www.reworked.co/collaboration-productivity/anthropic-adds-plugins-to-claude-cowork/`
- `https://github.com/swyxio/claude-plugins` (Cowork/Code plugin marketplace, komunitní)
- `https://alexmcfarland.substack.com/p/you-need-a-private-claude-plugin` (private Cowork marketplace — relevantní pro náš use-case)
- `https://claudemarketplaces.com/`

---

### 1.3 Formát záznamu zjištění (jednotný napříč fázemi 2–6)

Každé tvrzení zapisuji ve tvaru:

> **[Qx] Tvrzení.** — Zdroj: `<URL>` — Ověřeno: `YYYY-MM-DD` — Status: `✅ ověřeno` / `⚠️ k ověření` / `❓ rozpor`

- **✅ ověřeno** — doloženo aktuální **oficiální** dokumentací (skupina A/B).
- **⚠️ k ověření** — indikace pouze ze sekundárních zdrojů (C) nebo dokumentace mlčí → nevydávat za fakt.
- **❓ rozpor** — zdroje/tréninková data si protiřečí → rozepsat a označit, co převažuje.

---

### 1.4 Pravidlo pro rozpor (tréninková data vs. dokumentace)

1. **Vždy vítězí aktuální oficiální dokumentace** (Cowork je nová platforma — tréninková data mohou být zastaralá).
2. Rozpor explicitně zaznamenat (`❓ rozpor`) a uvést, co dokumentace říká a co tvrdila premisa/tréninková data.
3. Tvrzení bez opory v oficiálním zdroji → **nikdy** neprezentovat jako fakt; označit `⚠️ k ověření`.

---

### 1.5 Předběžné hypotézy k prioritnímu ověření (NEOVĚŘENO — z orientačního hledání)

> ⚠️ Následující jsou **signály z titulků/úryvků**, nikoli ověřená fakta. Prioritně prověřit ve fázích 2–4.

- **H1 — Premisa o `.plugin` ZIP — VYŘEŠENO ve Fázi 2 (upřesněno).** Pravda je „obojí": Cowork plugin se
  **vyvíjí jako adresář se schématem sdíleným s Claude Code** (`.claude-plugin/plugin.json`, `skills/*/SKILL.md`,
  `.mcp.json`) a **dodává se jako `.plugin` = ZIP archiv** tohoto adresáře. Premisa briefu o ZIP je tedy správná
  pro *dodací* formát, ale mylná v tom, že by šlo o *jiný* obsah než git adresář. ✅ viz výstup Fáze 2.
- **H2 — Marketplace přes GitHub repo — POTVRZENO ve Fázi 4.** Cowork org marketplace umí synchronizovat
  **privátní/interní GitHub repo** s `marketplace.json`; Claude Code navíc podporuje git URL (vč. **Azure DevOps**), `git-subdir`, `npm`, `url`. ✅
- **H3 — Org správa pluginů existuje — POTVRZENO ve Fázi 4.** Cowork má **Organization settings → Plugins**
  s režimy upload ZIP / GitHub sync a instalačními preferencemi (Required / Installed by default / Available / Not available). ✅

*(Tyto hypotézy řídí směr researche; potvrdit/vyvrátit z primárních zdrojů a podle toho přepsat.)*

---

### 1.6 Kostra výstupního dokumentu (dle briefu, sekce 5)

Finální soubor (návrh názvu `COWORK_MARKETPLACE_RESEARCH.md` — k potvrzení):

1. **Shrnutí (TL;DR)** — co Cowork marketplace vyžaduje + doporučené řešení.
2. **Research zjištění** — odpovědi Q1–Q6 se zdroji (URL).
3. **Srovnávací tabulka** Claude Code vs. Claude Cowork (Q7).
4. **Návrh architektury** — topologie (Mermaid), struktura repo, build & release (Azure DevOps), migrace, bezpečnost.
5. **Doporučení a další kroky** — prioritizováno (P1/P2/P3).
6. **Otevřené otázky a rizika** — agregace všech `⚠️ k ověření` a `❓ rozpor`.

---

---

## Výstup Fáze 2 — Formát pluginu a packaging (Q1, Q5)

**Status fáze:** ✅ Hotovo · **Datum:** 2026-06-01

**Zdroje (ověřeno proti oficiálnímu Anthropic GitHubu):**
- 🟢 **Oficiální** — `create-cowork-plugin/SKILL.md`: `https://github.com/anthropics/knowledge-work-plugins/blob/main/cowork-plugin-management/skills/create-cowork-plugin/SKILL.md`
- 🟢 **Oficiální** — `references/component-schemas.md`: `.../create-cowork-plugin/references/component-schemas.md`
- 🟢 **Oficiální** — příklad manifestu `cowork-plugin-management/.claude-plugin/plugin.json` (name + version `0.2.2` + description + author)
- 🟢 **Oficiální (Claude Code)** — Plugins reference: `https://code.claude.com/docs/en/plugins-reference`
- 🟡 **Zrcadlo (dodal uživatel)** — `https://www.claudepluginhub.com/skills/anthropics-cowork-plugin-management-cowork-plugin-management/create-cowork-plugin` *(429 při fetchi; obsah ověřen z oficiálního GitHubu výše)*

### Q1 — Formát pluginu pro Cowork

> **[Q1] Cowork plugin má DVĚ formy: (a) vývojovou = adresář, (b) dodací = `.plugin` ZIP.** — Zdroj: `create-cowork-plugin/SKILL.md` — ✅ ověřeno 2026-06-01

- **Vývojová forma = self-contained directory.** Layout (kebab-case názvy):
  ```
  plugin-name/
  ├── .claude-plugin/
  │   └── plugin.json        # POVINNÉ: manifest
  ├── skills/                # skills/<name>/SKILL.md (+ references/, examples/, scripts/)
  ├── agents/                # *.md (v Coworku „uncommon")
  ├── .mcp.json              # definice MCP serverů
  └── README.md
  ```
  Komponentní adresáře jsou v rootu, **nikdy uvnitř `.claude-plugin/`**. Legacy `commands/*.md` stále funguje, ale nové pluginy mají používat `skills/*/SKILL.md`.
- **Dodací forma = `.plugin` soubor = ZIP archiv** celého adresáře (viz Q5). V Cowork desktop appu se `.plugin`
  zobrazí v chatu jako rich preview a uživatel ho přijme tlačítkem.
- **Schéma je sdílené s Claude Code** (doslova: *„This schema is shared with Claude Code's plugin system"*).
  Rozdíl je v *cílovém prostředí* (Cowork = desktop app pro knowledge work) a v *dodání* (`.plugin` ZIP do `outputs/`).

**Manifest `.claude-plugin/plugin.json` (JSON):**

| Pole | Povinné | Poznámka |
|------|---------|----------|
| `name` | **Ano (jediné povinné)** | kebab-case, lowercase, bez mezer |
| `version` | Ne (doporučeno) | semver `MAJOR.MINOR.PATCH`, start `0.1.0` |
| `description` | Ne (doporučeno) | |
| `author` | Ne (doporučeno) | objekt `{ "name": ... }` |
| `homepage`, `repository`, `license`, `keywords` | Ne | metadata |
| `commands`, `agents`, `hooks`, `mcpServers` | Ne | custom cesty ke komponentám (doplňují auto-discovery) |

> Pozn.: Claude Code reference uvádí ještě bohatší schéma (`displayName`, `defaultEnabled`, `userConfig`, `channels`,
> `lspServers`, `experimental.*`, `dependencies`). Cowork skill používá jen podmnožinu — bohatší pole jsou Code-specifická
> nebo pokročilá. Pro Cowork je relevantní výše uvedená sada.

### Q5 — Build / packaging

> **[Q5] Žádný kompilační build — „packaging" = zazipování adresáře do `.plugin`.** — Zdroj: `create-cowork-plugin/SKILL.md` (Phase 5) — ✅ ověřeno 2026-06-01

- Pluginy jsou **file-based (markdown + JSON), „no code, no infrastructure, no build steps"** (knowledge-work-plugins README).
- **Packaging příkaz (z oficiálního skillu):**
  ```bash
  cd /path/to/plugin-dir && zip -r /tmp/plugin-name.plugin . -x "*.DS_Store" \
    && cp /tmp/plugin-name.plugin /path/to/outputs/plugin-name.plugin
  ```
  (Nejdřív zip do `/tmp/`, pak kopie do `outputs/` — kvůli oprávněním.) Název `.plugin` = `name` z manifestu.
- **Validace před zabalením:** `claude plugin validate <path-to-plugin-json>` (CLI), `--strict` pro CI.
  Pokud CLI není dostupné (uvnitř Coworku), skill předepisuje **manuální kontrolu**: existuje `plugin.json` s validním JSON a `name` v kebab-case; referencované adresáře existují a mají správné formáty; každý skill má `SKILL.md`.
- **Portabilita:** intra-plugin cesty vždy přes `${CLAUDE_PLUGIN_ROOT}`, nikdy absolutní cesty.

### 🟡 Předběžně zachyceno pro pozdější fáze (ze stejných zdrojů)

**Pro Q2 (Fáze 3) — komponenty a formát:**
- **Skills:** `skills/<name>/SKILL.md`, Markdown + YAML frontmatter. Povinné `name` + `description` (3. osoba, trigger fráze v uvozovkách), volitelné `metadata`. Progressive disclosure: tělo < 3 000 slov, detaily v `references/`. **Stejný formát jako Claude Code.**
- **MCP servery:** `.mcp.json`, klíč `mcpServers`. Typy: **stdio** (lokální proces, `command`+`args`), **SSE** (`type: sse`, `url`), **HTTP** (`type: http`, `url`, `headers`). Expanze `${VAR}` vč. `${CLAUDE_PLUGIN_ROOT}`. **Stejný formát jako Claude Code.**
- **Agents:** `agents/*.md` (v Coworku „uncommon"); frontmatter `name`, `description` (s `<example>`), `model`, `color`, `tools`.
- **Hooks:** `hooks/hooks.json` (v Coworku „rare"); prompt-based / command-based.
- Cowork UI sjednocuje „commands" i „skills" pod jeden pojem **„Skills"**.

**Pro Q6 (Fáze 5) — bezpečnost:**
- Schvalovací krok: `.plugin` se v chatu přijímá tlačítkem (preview + accept).
- Doporučení: credentials přes **env proměnné** (`${API_KEY}`), HTTPS pro remote MCP, least-privilege `tools`.
- `~~category` placeholdery + `CONNECTORS.md` pro tool-agnostické/externě sdílené pluginy (nahrazuje `cowork-plugin-customizer`).
- *(K doplnění ve F4/F5: marketplace pro organizaci, podpis/integrita ZIPu, org allow-listy — zatím NEOVĚŘENO.)*

### Dopady na návrh (předběžně)
- **Zdroj pravdy = git adresář** (sdílený formát s Claude Code) → **build artefakt = `.plugin` ZIP**. To přesně odpovídá zadání „zdroj pravdy vs. build artefakt".
- Packaging je triviální (`zip`) → CI na Azure DevOps = validace + zip + publikace, žádný kompilační krok.
- Sdílené schéma Skills/MCP → **migrace z Claude Code je z velké části kopie adresáře** (potvrdit ve Fázi 7).

---

> **Konec výstupu Fáze 2.**

---

## Výstup Fáze 4 — Marketplace/katalog, instalace, distribuce, verzování (Q3, Q4, +Q6) 

**Status fáze:** ✅ Hotovo · **Datum:** 2026-06-01

**Zdroje (oficiální):**
- 🟢 **Cowork guide** (dodal uživatel) — `https://claude.com/docs/cowork/guide/plugins`
- 🟢 **Help Center — Manage Cowork plugins for your organization** — `https://support.claude.com/en/articles/13837433-manage-claude-cowork-plugins-for-your-organization`
- 🟢 **Claude Code — Create and distribute a plugin marketplace** (formát `marketplace.json`) — `https://code.claude.com/docs/en/plugin-marketplaces`

### Q3 — Existuje marketplace/katalog? Publikace, konzumace, hosting

> **[Q3] Ano, Cowork má koncept marketplace. Default = oficiální Anthropic katalog; lze přidat další.** — Zdroj: Cowork guide — ✅ ověřeno 2026-06-01

**Cowork — dva režimy interního (org) marketplace** (Organization settings → Plugins; spravuje Owner/Primary Owner):

| Režim | Jak funguje | Hosting | Limit |
|-------|-------------|---------|-------|
| **Manuální upload ZIP** | Admin nahraje `.plugin` ZIP přes „Upload a file"; pluginy žijí jen v admin systému Cowork | Cowork (cloud) | ≤ 50 MB/soubor |
| **GitHub sync** | Připojení **privátního/interního GitHub repa** s `marketplace.json`; auto/manuální sync (až ~30 min) | **GitHub (github.com), privátní/interní** | „Public repos aren't allowed for organization marketplaces" |

> ⚠️ **Klíčové pro Fullsys (Azure DevOps stack):** Org-level GitHub sync je v dokumentaci vázán na **github.com privátní repo**.
> Naproti tomu **Claude Code** marketplace `source` typ `url` umí i **Azure DevOps** (cit.: *„The `.git` suffix is optional, so Azure DevOps and AWS CodeCommit URLs without the suffix work"*).
> → Pro Cowork org marketplace přímý Azure DevOps Repos hosting **NENÍ potvrzen** → **riziko/otevřená otázka** (řešení: zrcadlení Azure DevOps → GitHub, nebo manuální ZIP upload z Azure DevOps CI, nebo GitHub Enterprise). **K ověření.**

**Formát katalogu `.claude-plugin/marketplace.json`** (sdílený s Claude Code):

| Pole | Povinné | Poznámka |
|------|---------|----------|
| `name` | **Ano** | kebab-case, public-facing (`install x@<name>`); rezervované názvy nelze (`knowledge-work-plugins`, …) |
| `owner` | **Ano** | `{ name (povinné), email? }` |
| `plugins` | **Ano** | pole položek pluginů |
| `description`, `version`, `$schema`, `metadata.pluginRoot`, `allowCrossMarketplaceDependenciesOn` | Ne | metadata |

**Položka pluginu** — povinné `name` + `source`. `source` typy:

| `source` | Pole | Pozn. |
|----------|------|-------|
| relativní cesta `"./plugins/x"` | — | jen u git-hostovaného marketplace; musí začínat `./`, bez `..` |
| `github` | `repo`, `ref?`, `sha?` | |
| `url` | `url`, `ref?`, `sha?` | git URL — **funguje Azure DevOps / CodeCommit** |
| `git-subdir` | `url`, `path`, `ref?`, `sha?` | monorepo, sparse clone |
| `npm` | `package`, `version?`, `registry?` | i privátní registry |

Volitelná pole položky: `description`, `version`, `author`, `homepage`, `repository`, `license`, `keywords`, `category`, `tags`, `strict`, `defaultEnabled`, custom cesty komponent (`skills`/`commands`/`agents`/`hooks`/`mcpServers`/`lspServers`). `strict:false` = položka v katalogu je úplná definice (plugin nepotřebuje vlastní `plugin.json`).

### Q4 — Instalace, distribuce, update, verzování

> **[Q4] Instalace v Cowork přes UI (Customize → Plugins), nebo import `.plugin` souboru. Verze = semver / git SHA.** — Zdroj: Cowork guide + Code marketplaces — ✅ ověřeno 2026-06-01

**Instalace (Cowork uživatel):** Sidebar **Customize → Plugins → Browse plugins → Install** (případně přihlášení/autorizace). Alternativa: **upload `.plugin` souboru** na stránce Plugins.

**Org instalační preference** (admin nastaví per plugin): `Required` (povinný, nelze odinstalovat) · `Installed by default` · `Available for install` (self-service) · `Not available` (skrytý). Enterprise: **skupinová přepsání** (Custom access → Add groups), pravidlo „most permissive". Členové nesmí editovat org-managed pluginy.

**Update:**
- Cowork hlídá update z marketplace, ze kterého plugin pochází; varuje, pokud byl lokálně editován.
- Manuální ZIP: nahrání nového ZIP se stejným názvem **přepíše** předchozí verzi.
- GitHub sync: push + „Update", nebo auto-sync (~30 min).

**Verzování** (resoluce v pořadí): 1) `version` v `plugin.json` → 2) `version` v položce `marketplace.json` → 3) **git commit SHA** zdroje. Pro git-based source lze `version` vynechat → každý commit = nová verze (ideál pro interní/aktivní vývoj). Nemíchat `version` v plugin.json a v katalogu (plugin.json vyhrává). **Release channels** (stable/latest) = dva marketplaces na různé `ref`/`sha` + přiřazení skupinám přes managed settings.

**CLI (Claude Code, pro CI/automatizaci):** `claude plugin marketplace add <source> [@ref]`, `... list/remove/update`, `claude plugin install x@mp`, `claude plugin validate .`.

### Q6 — Bezpečnost, oprávnění, integrita (doplnění z F4)

> **[Q6] Explicitní podpis pluginů / kontrola integrity ZIPu NENÍ v žádném ze 3 zdrojů dokumentován.** — ✅ ověřeno (absence) 2026-06-01 / status `⚠️` pro tvrzení „neexistuje"

- **Podpis/integrita:** žádná zmínka o code-signingu, certifikátech ani hashích `.plugin`. Integrita je v praxi zajištěna *nepřímo*: privátní/interní repo, **admin kuratela** (org settings), **accept tlačítko** v chatu, a **pinning přes `ref`/`sha`** (40-znakový commit SHA = ověřitelná neměnnost zdroje). → V návrhu doporučit pinning na `sha` + privátní repo jako náhradu „podpisu". *(Zda Cowork ZIP integritu interně hashuje — k ověření.)*
- **Oprávnění / governance (Claude Code managed settings):** `strictKnownMarketplaces` (allow-list: `github` repo, `url`, `hostPattern`, `pathPattern`; `[]` = lockdown), `blockedMarketplaces`, `extraKnownMarketplaces` (auto-registrace), `enabledPlugins`. Vynucení před každou síťovou operací; uživatel/projekt to nepřepíše.
- **Auth privátních repo:** git credential helpers; auto-update přes `GITHUB_TOKEN`/`GITLAB_TOKEN`/`BITBUCKET_TOKEN` (v CI jako secret). 
- **Airgap/seed:** `CLAUDE_CODE_PLUGIN_SEED_DIR` (read-only předpřipravený cache), `CLAUDE_CODE_PLUGIN_KEEP_MARKETPLACE_ON_FAILURE=1`.
- *(Pozn.: governance přes managed settings je dokumentována pro Claude Code; ekvivalent pro Cowork je řešen přes Organization settings UI — viz Q3/Q4. Zda Cowork čte i `strictKnownMarketplaces` — k ověření ve Fázi 5.)*

### Dopady na návrh (Fáze 7)
- **Topologie pro Fullsys:** zdroj pravdy = git repo s `.claude-plugin/marketplace.json` + `plugins/<name>/` (adresáře). Dvě cesty publikace do Coworku: (A) **GitHub-synced privátní repo** (preferované, automatické), (B) **ZIP upload** z Azure DevOps CI (fallback nezávislý na GitHubu).
- **Azure DevOps:** funguje jako plugin `source url` v katalogu; pro org-level GitHub sync ale možná nutné **zrcadlit AzDO → privátní GitHub** (riziko k ověření).
- **Verzování:** doporučit semver v `plugin.json` pro stabilní release + `ref/sha` pinning v katalogu; release channels stable/latest pro pilotní vs. produkční skupiny.
- **„Podpis":** nahradit privátním repem + `sha` pinningem + admin kuratelou (žádný nativní signing).

---

> **Konec výstupu Fáze 4.**

---

## Výstup Fáze 5 — Bezpečnost, podpis, governance (dořešení Q6)

**Status fáze:** ✅ Hotovo · **Datum:** 2026-06-01

**Zdroje:**
- 🟢 **Oficiální** — Cowork on 3P / „MCP, plugins, skills, and hooks": `https://claude.com/docs/cowork/3p/extensions`
- 🟢 **Oficiální (issue tracker Anthropic)** — `[FEATURE] Plugin signing and integrity verification` #29729: `https://github.com/anthropics/claude-code/issues/29729`
- 🟢 **Oficiální (issue tracker)** — `Plugin marketplace does not support Azure DevOps git URLs` #31256: `https://github.com/anthropics/claude-code/issues/31256`
- 🟡 **Komunita/security** (jen kontext, ne fakta) — General Analysis, Repello, Harmonic Security blogy o Cowork security

### Q6a — Podpis a integrita: NEEXISTUJE nativně

> **[Q6] Pluginy se distribuují BEZ kryptografického podpisu a BEZ kontroly integrity; běží s plnými právy uživatele.** — Zdroj: issue #29729 (otevřený feature request) — ✅ ověřeno 2026-06-01

- Při `install`/`update` **není** ověření, že obsah je autentický/neporušený/od deklarovaného autora. Kompromitovaný marketplace tiše doručí škodlivý obsah. (Reálný precedens: **CVE-2025-59536**, RCE přes hooks v project settings.)
- **Podpis se týká jen `.mcpb` desktop extensions**, ne pluginů: `isDesktopExtensionSignatureRequired: true` (MDM). Pro `.plugin`/`org-plugins` ekvivalent neexistuje.
- **Náhrada „podpisu" v návrhu:** privátní repo + branch protection + signed commits, `sha` pinning v katalogu, hash-pinning na straně procesu, admin kuratela.

### Q6b — Governance: tři vrstvy managed deploymentu (Cowork on 3P)

> **[Q6] Admin řídí rozšíření přes managed config + filesystem `org-plugins/`, mimo claude.ai konzoli.** — Zdroj: `claude.com/docs/cowork/3p/extensions` — ✅ ověřeno 2026-06-01

| Vrstva | Provisioning | Doručení |
|--------|--------------|----------|
| **Managed MCP servers** | Admin | klíč `managedMcpServers` (remote HTTP/SSE nebo local stdio; OAuth; `headersHelper`+`headersHelperTtlSec`; `toolPolicy`) |
| **Organization plugins** | Admin | **filesystem** `org-plugins/` |
| **User extensions** | Uživatel | in-app UI |

- **`org-plugins/` cesty:** Windows `C:\Program Files\Claude\org-plugins/`, macOS `/Library/Application Support/Claude/org-plugins/`.
- **Struktura org pluginu:** `.claude-plugin/plugin.json` + **`version.json`** (změna stringu → re-sync při dalším startu) + `.mcp.json` (jen `type`,`url`,`oauth`) + `agents/`,`commands/`,`skills/`,`hooks/`.
- **`installationPreference`** v `plugin.json`: `required` / `auto_install` / `available`.
- **Per-tool policy locks** `toolPolicy`: `allow` / `ask` / `blocked` (pro pluginy přes `orgPluginSettings`).
- **Omezení uživatelů:** `isLocalDevMcpEnabled:false`, `isDesktopExtensionEnabled:false`, `isDesktopExtensionSignatureRequired:true`.
- **Integrační hranice = MCP:** *„Any MCP server reachable over HTTPS works"*; uživatelé **nesmí** přidávat vlastní remote MCP servery — jen admin přes `managedMcpServers` nebo `org-plugins/.mcp.json`. → **Přímo vynucuje princip „no direct outbound calls from skills — use MCP servers".**

### Q6c — Azure DevOps: potvrzené omezení

> **[Q6/Q3] ❓ Rozpor v dokumentaci × praxi.** Code docs uvádějí, že `url` source funguje pro Azure DevOps (bez `.git`), ale issue #31256 hlásí, že **marketplace `add` AzDO URL odmítá** (vyžaduje `.git` suffix, který AzDO nepoužívá). — ✅ zaznamenáno 2026-06-01

- Pro Fullsys → **nespoléhat na přímé připojení Azure DevOps Repos jako marketplace/plugin source**. Spolehlivé cesty: (a) **filesystem `org-plugins/`** nasazený MDM/CI z Azure DevOps (obchází git-sync úplně), (b) **zrcadlení AzDO → privátní GitHub**, (c) ZIP upload do Private Marketplace z AzDO pipeline.

### Tři potvrzené modely interní distribuce pro Fullsys (souhrn F4+F5)
1. **Private Marketplace — ZIP upload** (claude.ai console): ruční, ≤50 MB, rychlý start.
2. **Private Marketplace — GitHub sync** (claude.ai console): privátní github.com repo + `marketplace.json`, auto-sync po merge PR. *(AzDO přímo nepodporováno.)*
3. **Managed `org-plugins/` (3P/filesystem)**: nasazení přes MDM/deployment do `C:\Program Files\Claude\org-plugins/`, `version.json` triggeruje resync, governance přes managed config. **Nejvhodnější pro AzDO + Windows Fullsys.**

---

> **Konec výstupu Fáze 5.** Research kompletní (Q1–Q7 pokryto). Následuje syntéza: Fáze 6 (tabulka), 7 (návrh + Mermaid), 8 (finální dokument).
