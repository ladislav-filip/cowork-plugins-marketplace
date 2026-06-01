# PLAN.md — Research a návrh marketplace pro Claude Cowork

**Status:** ✅ Completed (2026-06-01) — výstup: [`COWORK_MARKETPLACE_RESEARCH.md`](./COWORK_MARKETPLACE_RESEARCH.md)
**Vytvořeno:** 2026-06-01
**Vedoucí:** LF (ladislav.filip@fullsys.cz)
**Zadání:** [`COWORK_MARKETPLACE_BRIEF.md`](./COWORK_MARKETPLACE_BRIEF.md)
**Typ:** Research + návrh architektury (dokument, **NE implementace**)
**Odhadovaný čas:** ~1 pracovní den (6–9 h)

> ⚠️ **Charakter úkolu:** Výstupem je **jeden Markdown dokument** (research report + návrh + doporučení).
> Tento plán proto NEpopisuje psaní kódu — fáze produkují **ověřené poznatky** a **sekce výstupního dokumentu**.
> Mantinely z briefu (sekce 6) platí napříč všemi fázemi:
> - ❌ Nic neimplementovat (žádné soubory pluginů, build skripty, kód).
> - ❌ Neupravovat stávající Claude Code marketplace.
> - ❌ Žádné reálné credentials — pouze placeholdery (`<API_KEY>`, `<DB_PASSWORD>`).
> - ❌ Nevydávat domněnky za fakta — neověřené označit jako **„k ověření"**.

---

## Architektonický přehled (přístup k řešení briefu)

### Hlavní přístup
Úkol je **research-driven**: nejdřív ověřit, jak Claude Cowork reálně distribuuje pluginy
(formát balíčku, manifest, komponenty, katalog, instalace, podpis), a teprve **na ověřených
zjištěních** postavit návrh samostatného interního Cowork marketplace pro Fullsys. Práce je
rozdělena na **research fáze (1–5)**, **syntézu (6)**, **návrh (7)** a **finalizaci (8)**.

### Oddělení odpovědností (fáze → výstup)
- **Research (fáze 1–5):** sběr faktů z **aktuální oficiální dokumentace Anthropic**, každé
  klíčové tvrzení s URL zdrojem; co nelze ověřit → explicitně **„k ověření"**.
- **Syntéza (fáze 6):** srovnávací tabulka Claude Code vs. Cowork.
- **Návrh (fáze 7):** topologie (Mermaid), struktura repo, build & release pipeline, migrace, bezpečnost.
- **Finalizace (fáze 8):** doporučení, rizika, kompletace dokumentu, QA (zdroje, placeholdery, validace diagramů).

### Klíčová rozhodnutí o postupu
- **Zdroj pravdy pro fakta:** výhradně oficiální dokumentace Anthropic (`docs.claude.com`,
  `docs.anthropic.com`, changelog/release notes), ověřená přes `WebSearch` / `WebFetch`,
  pro MCP/Agent SDK doplňkově `context7`. Komunitní zdroje jen jako indikace, vždy označené.
- **Stávající Claude Code marketplace** je v repu pouze popsán v briefu (fyzicky tu není) —
  slouží jen jako vstup pro pochopení, **co tým distribuuje** (Skills, MCP servery). Necílíme zpětnou kompatibilitu.
- **Jazyk a formát výstupu** dle org. instrukcí: čeština (technické termíny anglicky),
  primárně Markdown, diagramy v **Mermaid**.
- **Bezpečnostní princip** držený v návrhu: **„no direct outbound calls from skills — use MCP servers"**.
- **Pracovní artefakt:** finální dokument je navržen jako `COWORK_MARKETPLACE_RESEARCH.md`
  (název k potvrzení); během research fází se sbírají poznámky/zdroje, finální text vzniká ve fázích 6–8.

---

## Fáze 1: Příprava, scope a metodika researche

**Cíl:** Stanovit, které zdroje jsou důvěryhodné a jak se zaznamenávají, aby každé pozdější
tvrzení bylo doložitelné URL a aby se neověřitelné věci nevydávaly za fakta.

**Kroky:**
1. Znovu projít brief a vypsat 7 research otázek (sekce 3) jako checklist, na který se budou zjištění mapovat.
2. Definovat seznam primárních zdrojů k prověření (oficiální Anthropic dokumentace):
   - `docs.claude.com` / `docs.anthropic.com` — sekce Claude Cowork, Plugins, Skills, MCP, Agent SDK.
   - Anthropic changelog / release notes / blog (kvůli aktuálnosti — Cowork je nová platforma).
   - Případně oficiální GitHub repozitáře Anthropic (specifikace pluginu/manifestu) — pokud existují.
3. Definovat formát záznamu zjištění: ke každému tvrzení `tvrzení → zdroj (URL) → datum ověření → status (ověřeno / k ověření)`.
4. Stanovit pravidlo pro rozpor mezi tréninkovými daty a dokumentací: vždy vítězí aktuální dokumentace; rozpor poznamenat.
5. Nastínit kostru výstupního dokumentu dle sekce 5 briefu (6 sekcí: TL;DR, Research, Srovnání, Návrh, Doporučení, Rizika).

**Výstupní artefakty:**
- Pracovní checklist 7 research otázek + kostra dokumentu (zatím interní poznámky).
- Seznam kandidátních zdrojů s URL.

**Kritéria dokončení:**
- [ ] Existuje checklist mapující všech 7 otázek briefu na plánovaná zjištění.
- [ ] Je sepsán seznam ≥ 4 primárních oficiálních zdrojů (URL).
- [ ] Je definován jednotný formát citace zdroje a status „ověřeno / k ověření".
- [ ] Kostra výstupního dokumentu odpovídá 6 sekcím ze sekce 5 briefu.

---

## Fáze 2: Research — formát pluginu a packaging Cowork

**Cíl:** Ověřit, jak fyzicky vypadá Cowork plugin (potvrdit/vyvrátit `.plugin` ZIP), co obsahuje
manifest a jaká jsou povinná pole, a jak se balíček sestavuje. Pokrývá otázky 1 a 5 briefu.

**Kroky:**
1. `WebSearch` na: „Claude Cowork plugin format", „Claude Cowork .plugin package", „Cowork plugin manifest".
2. `WebFetch` oficiální stránky o Cowork pluginech; vytěžit: typ balíčku (ZIP `.plugin`?), vnitřní strukturu adresářů, název a formát manifestu.
3. Zjistit **povinná vs. volitelná pole manifestu** (např. name, version, popis, vstupní body, deklarace komponent) — citovat přesné názvy polí.
4. Ověřit **build/packaging**: existuje oficiální CLI/nástroj na sestavení `.plugin`? Manuálně, CLI, nebo CI? Jaké jsou požadavky na obsah/strukturu.
5. Vše zaznamenat s URL; co dokumentace neuvádí, označit **„k ověření"** (neodhadovat strukturu).

**Výstupní artefakty:**
- Sekce „Formát pluginu" a „Build/packaging" konceptu (odpovědi na otázky 1 a 5) se zdroji.

**Kritéria dokončení:**
- [ ] Potvrzeno/vyvráceno, zda je balíček `.plugin` ZIP, s odkazem na zdroj (URL).
- [ ] Popsána vnitřní struktura balíčku a název/umístění manifestu.
- [ ] Vyjmenována povinná pole manifestu (nebo označeno „k ověření", pokud dokumentace mlčí).
- [ ] Popsán způsob sestavení balíčku (manuál/CLI/CI) se zdrojem.

---

## Fáze 3: Research — komponenty (Skills, MCP servery) a rozdíly ve formátu

**Cíl:** Ověřit, zda Cowork plugin podporuje Skills a MCP servery, v jakém formátu, a jak se to
liší od Claude Code (`SKILL.md`, `.mcp.json`). Pokrývá otázku 2 briefu.

**Kroky:**
1. `WebSearch` + `WebFetch`: podpora Skills v Cowork pluginu — formát (je to také `SKILL.md`? jiná struktura?), umístění v balíčku.
2. Ověřit podporu **MCP serverů** v Cowork pluginu — konfigurace (ekvivalent `.mcp.json`?), typy transportů (stdio/HTTP), způsob deklarace.
3. Doplňkově `context7` pro aktuální MCP / Agent SDK dokumentaci (resolve-library-id → query-docs) k upřesnění formátu MCP konfigurace.
4. Identifikovat konkrétní rozdíly oproti Claude Code formátu (názvy souborů, schémata, umístění) — připravit podklad pro srovnávací tabulku (fáze 6).
5. Zaznamenat se zdroji; rozdíly bez opory v dokumentaci označit **„k ověření"**.

**Výstupní artefakty:**
- Sekce „Komponenty" konceptu (Skills + MCP) s explicitním srovnáním Code vs. Cowork na úrovni formátu.

**Kritéria dokončení:**
- [ ] Doloženo, zda Cowork plugin podporuje Skills, a v jakém formátu (URL).
- [ ] Doloženo, zda/jak Cowork plugin deklaruje MCP servery (URL).
- [ ] Sepsán seznam konkrétních formátových rozdílů Code vs. Cowork (vstup pro fázi 6).
- [ ] Neověřitelné body explicitně označeny „k ověření".

---

## Fáze 4: Research — marketplace/katalog, instalace, distribuce, verzování

**Cíl:** Ověřit, zda pro Cowork existuje koncept marketplace indexu, jak se katalog publikuje
a konzumuje (hosting), a jak probíhá instalace, update a verzování. Pokrývá otázky 3 a 4.

**Kroky:**
1. `WebSearch` + `WebFetch`: „Claude Cowork marketplace", „Cowork plugin catalog", „Cowork install plugin", „Cowork plugin update".
2. Zjistit, zda existuje **index/katalog** (ekvivalent `marketplace.json`) a jeho formát; pokud ne, popsat reálný distribuční mechanismus.
3. Ověřit **hosting** katalogu/balíčků: Git, HTTP(S) endpoint, registry, file share — co Cowork klient podporuje.
4. Popsat **instalační tok** z pohledu uživatele (kde plugin najde, jak ho nainstaluje) a **update + verzování** (semver, commit SHA, jiné?).
5. Zaznamenat se zdroji; chybějící informace označit **„k ověření"** (nedomýšlet existenci marketplace, pokud není doložena).

**Výstupní artefakty:**
- Sekce „Marketplace/katalog" a „Instalace, distribuce, verzování" konceptu se zdroji.

**Kritéria dokončení:**
- [ ] Doloženo, zda Cowork má koncept marketplace indexu (a jeho formát), nebo jaký je alternativní distribuční model (URL).
- [ ] Popsány podporované možnosti hostingu katalogu/balíčků.
- [ ] Popsán instalační tok a mechanismus update + verzování.
- [ ] Neověřitelné body označeny „k ověření".

---

## Fáze 5: Research — bezpečnost, podpis a oprávnění

**Cíl:** Ověřit, zda Cowork podporuje/vyžaduje podpis pluginů, kontrolu integrity a model
oprávnění (permissions). Pokrývá otázku 6 briefu.

**Kroky:**
1. `WebSearch` + `WebFetch`: „Claude Cowork plugin signing", „Cowork plugin permissions", „Cowork plugin security / integrity".
2. Zjistit, zda existuje **podpis balíčku** a kontrola integrity (hash, podpisový řetězec) — povinné vs. volitelné.
3. Ověřit **model oprávnění**: deklaruje plugin požadované permissions? Jak je uživatel schvaluje? Sandboxing?
4. Zachytit bezpečnostní doporučení Anthropic relevantní pro **interní** (firemní) distribuci.
5. Zaznamenat se zdroji; mezery označit **„k ověření"**.

**Výstupní artefakty:**
- Sekce „Bezpečnost a podpis" konceptu se zdroji + podklad pro bezpečnostní část návrhu (fáze 7).

**Kritéria dokončení:**
- [ ] Doloženo, zda Cowork podporuje/vyžaduje podpis a kontrolu integrity (URL).
- [ ] Popsán model oprávnění (permissions) a jejich schvalování.
- [ ] Shrnuta bezpečnostní doporučení relevantní pro interní distribuci.
- [ ] Neověřitelné body označeny „k ověření".

---

## Fáze 6: Syntéza — srovnávací tabulka Claude Code vs. Claude Cowork

**Cíl:** Z ověřených zjištění (fáze 2–5) sestavit přehlednou srovnávací tabulku, která je
páteří pro rozhodnutí o návrhu. Pokrývá otázku 7 a sekci 3 výstupu.

**Kroky:**
1. Definovat řádky tabulky: distribuce, formát balíčku, manifest, komponenty (Skills/MCP), katalog/index, hosting, instalace, update, verzování, podpis, oprávnění.
2. Doplnit sloupce **Claude Code** (z popisu v briefu — git-based, `marketplace.json`, `SKILL.md`, `.mcp.json`) a **Claude Cowork** (z fází 2–5).
3. Ke každé buňce s nejistotou připojit poznámku „k ověření" + zdroj, pokud existuje.
4. Pod tabulku napsat 3–5 vět shrnujících **nejdůležitější dopady rozdílů** na návrh interního marketplace.

**Výstupní artefakty:**
- Hotová srovnávací tabulka Code vs. Cowork (sekce 3 dokumentu) + komentář k dopadům.

**Kritéria dokončení:**
- [ ] Tabulka pokrývá ≥ 10 dimenzí (distribuce, manifest, komponenty, instalace, verzování, podpis, …).
- [ ] Každý řádek má hodnotu pro oba systémy, nejisté buňky označeny „k ověření".
- [ ] Pod tabulkou je shrnutí dopadů rozdílů na návrh.

---

## Fáze 7: Návrh architektury interního Cowork marketplace pro Fullsys

**Cíl:** Na základě ověřeného researche navrhnout samostatný interní Cowork marketplace
(topologie, struktura repo, build & release, migrace, bezpečnost). Pokrývá sekci 4 briefu.

**Kroky:**
1. **Topologie:** navrhnout, kde katalog žije, jak se publikuje a jak ho Cowork klient konzumuje; vytvořit **Mermaid** diagram (zdroj pravdy → build → publikace katalogu/artefaktů → klient). Diagram validovat (`mcp__claude_ai_Mermaid_Chart__validate_and_render_mermaid_diagram`).
2. **Struktura repo:** popsat organizaci zdrojových souborů pluginů a oddělení **zdroj pravdy** (zdrojové soubory) vs. **build artefakt** (`.plugin`). Bez vytváření souborů — jen popis stromu v textu/Mermaid.
3. **Build & release pipeline:** koncept packagingu, verzování (semver), publikace katalogu, CI na **Azure DevOps** (kroky pipeline na úrovni konceptu, ne YAML implementace).
4. **Migrace obsahu:** popsat na úrovni konceptu, jak se stávající Skills/MCP z Claude Code formátu přenesou do Cowork formátu (mapování `SKILL.md`/`.mcp.json` → Cowork ekvivalenty z fáze 3).
5. **Bezpečnost integrací:** zapracovat princip **„no direct outbound calls from skills — use MCP servers"**; popsat správu tajemství přes placeholdery (`<API_KEY>`, `<DB_PASSWORD>`) a podpis/integritu katalogu (z fáze 5).
6. Označit části návrhu, které stojí na nejistém researchi, jako podmíněné výsledkem „k ověření".

**Výstupní artefakty:**
- Sekce „Návrh architektury" dokumentu vč. validovaného Mermaid diagramu topologie.

**Kritéria dokončení:**
- [ ] Mermaid diagram topologie je vložen a **validní** (projde validací renderu).
- [ ] Popsána struktura repo s explicitním oddělením zdroj pravdy vs. `.plugin` artefakt.
- [ ] Popsána build & release pipeline na Azure DevOps (semver, packaging, publikace katalogu) na úrovni konceptu.
- [ ] Popsán koncept migrace Skills/MCP z Claude Code do Cowork formátu.
- [ ] Bezpečnostní část obsahuje princip „no direct outbound calls from skills" a používá pouze placeholdery (žádné reálné credentials).

---

## Fáze 8: Finalizace dokumentu — TL;DR, doporučení, rizika a QA

**Cíl:** Zkompletovat výstupní dokument do podoby ze sekce 5 briefu, doplnit TL;DR, prioritizovaná
doporučení a otevřené otázky/rizika, a provést kontrolu kvality a souladu s mantinely.

**Kroky:**
1. Sestavit finální dokument (název k potvrzení, návrh `COWORK_MARKETPLACE_RESEARCH.md`) v pořadí: TL;DR → Research zjištění → Srovnávací tabulka → Návrh architektury → Doporučení → Rizika.
2. Napsat **TL;DR**: co Cowork marketplace vyžaduje a jaké řešení se doporučuje (3–6 vět).
3. Napsat **prioritizovaný seznam doporučení a dalších kroků** (P1/P2/P3).
4. Napsat **otevřené otázky a rizika**: vše označené „k ověření" převést do explicitního seznamu k rozhodnutí/ověření.
5. **QA průchod:** ověřit, že (a) každé klíčové tvrzení má URL zdroj nebo je označeno „k ověření"; (b) nikde nejsou reálné credentials, jen placeholdery; (c) všechny Mermaid diagramy jsou validní; (d) jazyk je čeština s anglickou tech. terminologií; (e) nebyl vytvořen žádný kód/plugin ani upraven stávající Claude Code marketplace.

**Výstupní artefakty:**
- Finální `*.md` dokument se všemi 6 sekcemi (jediný hmatatelný výstup celého úkolu).

**Kritéria dokončení:**
- [ ] Dokument obsahuje všech 6 sekcí dle sekce 5 briefu ve správném pořadí.
- [ ] TL;DR jasně formuluje požadavky a doporučené řešení.
- [ ] Doporučení jsou prioritizovaná (P1/P2/P3).
- [ ] Sekce rizik obsahuje všechny body „k ověření".
- [ ] QA checklist splněn (zdroje, žádné credentials, validní Mermaid, jazyk, žádná implementace).

---

## Tracking tabulka

| Fáze | Název | Status | Zahájeno | Dokončeno | Poznámky |
|------|-------|--------|----------|-----------|----------|
| 1 | Příprava, scope, metodika | ✅ Hotovo | 2026-06-01 | 2026-06-01 | Výstup v `RESEARCH_NOTES.md`; ověřeny reálné zdroje, definována metodika |
| 2 | Research: formát pluginu + packaging | ✅ Hotovo | 2026-06-01 | 2026-06-01 | Ověřeno z ofic. Anthropic GitHubu (`create-cowork-plugin`). Q1+Q5 hotové, Q2/Q6 z větší části zachyceny. Klíč: zdroj = adresář (sdílený s Code), dodání = `.plugin` ZIP |
| 3 | Research: komponenty (Skills, MCP) | ✅ Hotovo | 2026-06-01 | 2026-06-01 | Q2 dokončeno: Skills/MCP formát shodný s Claude Code (sekce 2 dokumentu) |
| 4 | Research: katalog, instalace, verzování | ✅ Hotovo | 2026-06-01 | 2026-06-01 | Q3+Q4 ověřeny, Q6 z velké části. Cowork org marketplace: ZIP upload / GitHub sync. Podpis nedokumentován. Azure DevOps = riziko pro org GitHub sync |
| 5 | Research: bezpečnost a podpis | ✅ Hotovo | 2026-06-01 | 2026-06-01 | Podpis NEEXISTUJE (#29729); governance = 3 vrstvy (managedMcpServers / org-plugins / UI) |
| 6 | Syntéza: srovnávací tabulka | ✅ Hotovo | 2026-06-01 | 2026-06-01 | 14 dimenzí Code vs. Cowork (sekce 3 dokumentu) |
| 7 | Návrh architektury | ✅ Hotovo | 2026-06-01 | 2026-06-01 | Mermaid topologie (validní), struktura repo, AzDO CI, migrace, bezpečnost |
| 8 | Finalizace dokumentu + QA | ✅ Hotovo | 2026-06-01 | 2026-06-01 | `COWORK_MARKETPLACE_RESEARCH.md` — 6 sekcí, QA OK |

**Statuses:** ⏳ Čeká · 🔄 Probíhá · ✅ Hotovo · ⛔ Zablokováno

---

## Jak pokračovat

Implementaci plánu (tj. samotný research a sepsání dokumentu) provedeme po schválení tohoto plánu —
fázi po fázi. Doporučený příkaz pro start: *„Otevři PLAN.md a proveď POUZE Fázi 1."*
Pro hloubkový vícezdrojový research s ověřováním tvrzení lze ve fázích 2–5 využít skill **`deep-research`**.
