# fis-helper (ukázkový plugin)

Ukázkový doménový plugin pro Claude Cowork v kontextu **FIS** (core ERP Fullsys: Uniface + Oracle).
Slouží jako **vzor** pro reálné doménové pluginy — demonstruje skill, který popisuje workflow,
ale veškerá data čte přes **interní MCP server**, nikdy přímo z databáze.

## Obsah

- `skills/kontrolni-hlaseni/` — příprava a kontrola kontrolního hlášení DPH z dat FIS.
- `.mcp.json` — definice serveru `fis-mcp` (HTTP/HTTPS, auth přes `${FIS_MCP_TOKEN}`).

## Bezpečnostní princip

> **„No direct outbound calls from skills — use MCP servers."**

Skill nikdy nevolá Oracle/FIS přímo. Server `fis-mcp` provisionuje **admin** přes `managedMcpServers`
(uživatel ho nesmí přidat ani odebrat). Credentials se nikdy neukládají do repa — pouze `${ENV_VAR}`.

## Konfigurace (admin)

`.mcp.json` používá expanzi proměnných prostředí:

| Proměnná | Význam |
|----------|--------|
| `${FIS_MCP_URL}` | HTTPS endpoint interního FIS MCP serveru |
| `${FIS_MCP_TOKEN}` | krátkodobý SSO/access token (ideálně přes `headersHelper` v managed configu) |

> ⚠️ Toto je **ukázka**. Reálné názvy nástrojů a schéma MCP serveru `fis-mcp` definuje tým FIS.
> Žádná reálná data, IČO, částky ani tokeny nepatří do tohoto repozitáře — pouze placeholdery.
