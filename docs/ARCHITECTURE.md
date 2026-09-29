# Architecture

How the encarta-stack services fit together. Source of truth for images,
ports, internal addresses and integrations. Update in the same commit as any
change to `stack/docker-compose.yml`.

Facts below were checked against upstream repositories on **2026-09-29**
(kiwix/kiwix-tools, searxng/searxng, open-webui/open-webui, ollama/ollama,
ItzCrazyKns/Vane). Items marked *(verify)* still need a live test in Phase 1.

## Services

| Service | Image | Container port | Host port (default) | Internal address | Data mount | License |
|---|---|---|---|---|---|---|
| kiwix | `ghcr.io/kiwix/kiwix-serve` | 8080 | 8080 | `http://kiwix:8080` | `/data` ← `ZIM_DIR` (ro) | GPL-3.0 |
| searxng | `docker.io/searxng/searxng` | 8080 | 8081 | `http://searxng:8080` | `/etc/searxng` ← `stack/searxng`, `/var/cache/searxng` | AGPL-3.0 |
| ollama | `docker.io/ollama/ollama` | 11434 | not published | `http://ollama:11434` | `/root/.ollama` | MIT |
| open-webui | `ghcr.io/open-webui/open-webui` | 8080 | 3000 | `http://open-webui:8080` | `/app/backend/data`, `/exports` | Open WebUI License (BSD-3 + branding clause) |
| vane | `docker.io/itzcrazykns1337/vane` (slim variant) | 3000 | 3001 | `http://vane:3000` | `/home/vane/data` | MIT |
| Euro-Office Document Server | *external — separate project* | — | — | `EUROOFFICE_URL` | — | AGPL-3.0 (ONLYOFFICE-derived fork) |

Host ports bind to `BIND_ADDR` (default `127.0.0.1`). All services share the
default compose network `encarta-stack_default`.

## Diagram

```
                           Browser / (Phase 4) Aero shell (Tauri)
                 ┌──────────────┬─────────────┬──────────────┬───────────────┐
                 ▼              ▼             ▼              ▼               ▼
          ┌────────────┐ ┌────────────┐ ┌──────────┐ ┌─────────────┐ ┌──────────────┐
          │ Open WebUI │ │    Vane    │ │  kiwix-  │ │   SearXNG   │ │  Euro-Office │
          │   :3000    │ │   :3001    │ │  serve   │ │    :8081    │ │ Doc Server   │
          └─┬──┬──┬──┬─┘ └──┬─────┬───┘ │  :8080   │ └──────▲──────┘ │  (external)  │
            │  │  │  │      │     │     └────▲─────┘        │        └──────▲───────┘
   Ollama API│  │  │  │      │     └──── JSON search ────────┤               │
            │  │  │  └──────┼────────── JSON search ────────┘               │
            │  │  └─────────┼── tools: /search, /raw (Phase 2) ─┘             │
            │  └────────────┼── writes .md/.docx → shared exports ──────────┘
            ▼               ▼                                 (opened via connector — Decide)
          ┌──────────────────────┐
          │  Ollama  :11434      │  models in DATA_DIR/ollama
          └──────────────────────┘
   ZIM files in ZIM_DIR ──► kiwix (read-only)
```

Principle: the AI reaches the encyclopedia **only** through kiwix-serve's
full-text search and article endpoints, called as tools at question time.
There is no vector index of ZIM content.

## Integrations

| From | To | How | Config |
|---|---|---|---|
| Open WebUI | Ollama | Ollama HTTP API | `OLLAMA_BASE_URL=http://ollama:11434` |
| Open WebUI | SearXNG | Built-in web search, JSON | `ENABLE_WEB_SEARCH=true`, `WEB_SEARCH_ENGINE=searxng`, `SEARXNG_QUERY_URL=http://searxng:8080/search?q=<query>` (persistent config: first start only) |
| Open WebUI tool `wiki_search` (Phase 2) | kiwix | `GET /search?books.name=<zim>&pattern=<q>&format=xml&pageLength=<n>` (public API; `pageLength` ≤ 140; multi-ZIM search requires same language) | `KIWIX_URL=http://kiwix:8080` (tool valve) |
| Open WebUI tool `wiki_article` (Phase 2) | kiwix | `GET /raw/<zim>/content/<path>` (public, unprocessed HTML); `/suggest?content=<zim>&term=<t>&count=<n>` for title lookup *(verify)* | same |
| Open WebUI tool `web_search` (Phase 2) | SearXNG | `GET /search?q=<q>&format=json` | `SEARXNG_URL=http://searxng:8080` |
| Open WebUI tool `save_document` (Phase 2) | shared exports | Write `.md`/`.docx` to `/exports` | `EXPORTS_DIR` |
| Exports | Euro-Office | Document Server needs a host app to give it a file URL + callback — mechanism is a **Decide** item | `EUROOFFICE_URL`, `EUROOFFICE_JWT_SECRET` |
| Vane | SearXNG | JSON search | `SEARXNG_API_URL=http://searxng:8080` |
| Vane | Ollama | Ollama API (confirmed in Vane's first-run setup UI) | `OLLAMA_BASE_URL=http://ollama:11434` |
| Aero shell (Phase 4) | all of the above | HTTP APIs | TBD |

## Pinned versions

Filled in only after a tag has been pulled and verified working.

| Service | Tag | Digest | Verified on | Notes |
|---|---|---|---|---|
| | | | | |

## Tools (Open WebUI)

Filled in during Phase 2.

| Tool | File | Calls | Purpose | Tests |
|---|---|---|---|---|
| | | | | |
