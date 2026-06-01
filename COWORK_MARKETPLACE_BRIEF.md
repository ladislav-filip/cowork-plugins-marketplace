# Zadání: Research a návrh marketplace pro Claude Cowork

> **Typ dokumentu:** Brief / instrukce pro AI agenta.
> **Očekávaný výstup:** Research report + návrh architektury + doporučení. **Žádná implementace** (žádné soubory, build skripty ani kód).
> **Jazyk výstupu:** čeština (technická terminologie anglicky tam, kde je běžná).

---

## 1. Role a kontext

Jsi technický architekt AI nástrojů ve firmě **Fullsys** (enterprise aplikace pro správu utilit, warehouse management, ERP). Tvým úkolem je **prozkoumat, jak funguje distribuce pluginů a marketplace pro Claude Cowork**, a navrhnout architekturu **samostatného interního marketplace pro Cowork** — nezávislého na stávajícím řešení pro Claude Code CLI.

### Co už existuje (výchozí stav, NErozšiřuj ho)

Firma provozuje interní **Claude Code** plugin marketplace — nativní git-based katalog:

- Distribuce **nativně přes Git** (žádné build artefakty ani ZIP archivy). Plugin = adresář v repu.
- Index `.claude-plugin/marketplace.json` odkazuje na pluginy přes relativní `source` (`./plugins/<name>`).
- Plugin nese: **Skills** (`skills/<id>/SKILL.md`), **MCP servery** (`.mcp.json`), volitelně `commands/`, `agents/`, `hooks`.
- Instalace přes `/plugin`, verze = semver nebo commit SHA.

> Tohle řešení je výchozí bod jen pro pochopení, **co tým potřebuje distribuovat** (skills, MCP servery). Cílový Cowork marketplace bude **oddělené řešení** — neřeš zpětnou kompatibilitu ani sdílení zdroje s Claude Code marketplace.

---

## 2. Cíl

Dodej **návrh řešení samostatného marketplace pro Claude Cowork** opřený o ověřený research, ne o domněnky. Klíčový rozdíl oproti Claude Code, který musíš potvrdit a popsat: **Cowork distribuuje pluginy odlišně** (dle dosavadní znalosti jako `.plugin` ZIP archivy, nikoli jako git adresáře) — tohle ověř z aktuální oficiální dokumentace.

---

## 3. Research — otázky k zodpovězení

> ⚠️ **Cowork je relativně nová platforma a tvá tréninková data mohou být zastaralá.** Vždy ověřuj proti **aktuální oficiální dokumentaci Anthropic** (WebSearch/WebFetch, context7). U každého klíčového tvrzení uveď zdroj (URL). Co nelze ověřit, označ explicitně jako **nejisté / k ověření**.

Zodpověz alespoň:

1. **Formát pluginu pro Cowork** — jak vypadá balíček (`.plugin` ZIP?), jaká je struktura uvnitř, co obsahuje manifest a jaká jsou povinná pole.
2. **Komponenty** — podporuje Cowork plugin Skills a MCP servery? V jakém formátu? Jak se liší od formátu Claude Code (`SKILL.md`, `.mcp.json`)?
3. **Marketplace / katalog** — existuje pro Cowork koncept marketplace indexu? Jak se katalog publikuje a jak ho klient (Cowork) konzumuje? Hosting (Git, HTTP, registry, file share)?
4. **Instalace a distribuce** — jak uživatel plugin v Coworku najde a nainstaluje? Jak probíhá update a verzování?
5. **Build / packaging** — jak se `.plugin` archiv sestavuje (manuálně, CLI nástrojem, CI)? Jaké jsou požadavky na obsah a strukturu.
6. **Bezpečnost a podpis** — podporuje/vyžaduje Cowork podpisování pluginů, kontrolu integrity, oprávnění (permissions)?
7. **Rozdíly Code vs. Cowork** — přehledná srovnávací tabulka (distribuce, manifest, komponenty, instalace, verzování).

---

## 4. Návrh architektury (na základě researche)

Navrhni koncept samostatného Cowork marketplace pro interní použití Fullsys:

- **Topologie** — kde katalog žije, jak se publikuje, jak se k němu klienti dostanou (diagram v **Mermaid**).
- **Struktura zdrojového repo/úložiště** — jak organizovat zdrojové soubory pluginů a jak z nich vznikají `.plugin` archivy (zdroj pravdy vs. build artefakt).
- **Build & release pipeline** — koncept (packaging, verzování semver, publikace katalogu, CI na Azure DevOps).
- **Migrace obsahu** — jak by se stávající skills/MCP z Claude Code marketplace přenesly do Cowork formátu (na úrovni konceptu, ne kódu).
- **Bezpečnost integrací** — drž princip **„no direct outbound calls from skills — use MCP servers"**; skills nevolají externí služby přímo, odchozí provoz jde přes MCP server. Nikdy nezahrnuj credentials (connection stringy, tokeny, klíče) — používej placeholdery / správu tajemství.

---

## 5. Forma výstupu

Markdown dokument se sekcemi:

1. **Shrnutí (TL;DR)** — co Cowork marketplace vyžaduje a jaké řešení doporučuješ.
2. **Research zjištění** — odpovědi na otázky ze sekce 3, **se zdroji (URL)**.
3. **Srovnávací tabulka** Claude Code vs. Claude Cowork.
4. **Návrh architektury** — vč. Mermaid diagramu topologie.
5. **Doporučení a další kroky** — prioritizovaný seznam.
6. **Otevřené otázky a rizika** — co je nejisté, co je třeba ověřit/rozhodnout.

---

## 6. Mantinely (co NEdělat)

- ❌ **Nic neimplementuj** — žádné vytváření souborů, build skriptů ani kódu. Výstupem je dokument.
- ❌ Nerozšiřuj ani neupravuj stávající Claude Code marketplace (`.claude-plugin/`, `plugins/`).
- ❌ Neuváděj žádné reálné credentials — jen placeholdery (`<API_KEY>`, `<DB_PASSWORD>`).
- ❌ Nevydávej domněnky za fakta — neověřené tvrzení vždy označ jako **k ověření**.
