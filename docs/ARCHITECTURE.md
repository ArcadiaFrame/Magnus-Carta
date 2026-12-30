# Architecture

How the encarta-stack (internal codename) services fit together. Source of
truth for images, ports, internal addresses and integrations. Update in the
same commit as any change to `stack/docker-compose.yml`.

Facts below were checked against upstream repositories and registries on
**2026-09-29** (kiwix/kiwix-tools, kiwix/libkiwix, searxng/searxng,
open-webui/open-webui, ollama/ollama, ItzCrazyKns/Vane).

## Hosts

| Host | Role | Runs |
|---|---|---|
| Service host (`BIND_ADDR`, name TBD) | This compose stack | kiwix, SearXNG, Open WebUI, Vane; `DATA_DIR` and `ZIM_DIR` on local disk |
| DS9 (OptiPlex 7070, T1000 4 GB, 32 GB RAM) | LLM runtime (external) | Ollama at `OLLAMA_BASE_URL` |
| Nextcloud host (external) | Files + document editing | Nextcloud + Euro-Office Document Server (upstream image) |
| Nginx Proxy Manager host (external) | Reverse proxy | Internal hostnames → `BIND_ADDR:<port>` |
| Empok Nor (NAS) | Backups | Backup target |
| Cloudflare Tunnel | *Not used for this stack yet* | Only after Cloudflare Access policies exist |

## Services in our compose file

| Service | Image | Container port | Host port (on `BIND_ADDR`) | Internal address | Data mount | License |
|---|---|---|---|---|---|---|
| kiwix | `ghcr.io/kiwix/kiwix-serve` | 8080 | 8080 | `http://kiwix:8080` | `/data` ← `ZIM_DIR` (ro) | GPL-3.0 |
| searxng | `docker.io/searxng/searxng` | 8080 | 8081 | `http://searxng:8080` | `/etc/searxng` ← `stack/searxng`, `/var/cache/searxng` | AGPL-3.0-or-later |
| open-webui | `ghcr.io/open-webui/open-webui` | 8080 | 3000 | `http://open-webui:8080` | `/app/backend/data` | Open WebUI License (BSD-3 + branding clause) — accepted |
| vane | `docker.io/itzcrazykns1337/vane` (slim) | 3000 | 3001 | `http://vane:3000` | `/home/vane/data` | MIT |

## External services (connected by URL only)

| Service | Where | Address | License | Notes |
|---|---|---|---|---|
| Ollama | DS9 | `OLLAMA_BASE_URL` (port 11434) | MIT | Must listen on LAN (`OLLAMA_HOST=0.0.0.0:11434`). Starter model `qwen3.5:9b` |
| Euro-Office Document Server | With the owner's Nextcloud | `EUROOFFICE_URL`, `EUROOFFICE_JWT_SECRET` | AGPL-3.0 (ONLYOFFICE-derived) | **Upstream Euro-Office image** for now. Later, possibly a quill-office Document Server build (see below) |
| Nextcloud | Owner's Nextcloud host | TBD (Phase 2) | AGPL-3.0 | Phase 2 document path: exports saved to a Nextcloud folder, opened in Euro-Office from there |
| Canvas LMS | Homelab, its own deployment, already running (host TBD) | `CANVAS_URL` (TBD) | AGPL-3.0 (Instructure) | Self-hosted, so courses work with the WAN down. Operated by the course builder, not by this stack; never added to our compose (rule 8) |

### Office suite

- **quill-office** (`github.com/____/quill-office`, owner's fork) is the
  office suite for the **desktop app**. Not part of this repo; never vendored
  or built here.
- **Server-side editing** uses the **upstream Euro-Office Document Server**
  image, running with Nextcloud.
- **Later (parking lot):** build a quill-office Document Server so the Aero
  theme also appears in browser editing, and share one Aero theme between the
  quill-office desktop app and the stack's shell (PLAN.md, Phase 6).

## Planned modules (not in compose yet)

Added one per commit in their phase; licenses checked before adding. See
`docs/VISION.md` for why each one is there.

| Module | Phase | Candidate | License | Talks to | Notes |
|---|---|---|---|---|---|
| Library scripts + catalog | 3 | Our scripts (`scripts/content/`) | ours | kiwix, Kiwix OPDS catalog, Empok Nor | Packs × tiers, sha256, catalog, NAS mirror |
| Learn: topic wikis | 4 | STORM / Co-STORM (`knowledge-storm`, Stanford OVAL) | MIT | Ollama (DS9), kiwix via our `KiwixRM`, SearXNG via STORM's `SearXNG` retriever | Upstream example: `examples/storm_examples/run_storm_wiki_ollama_with_searxng.py`. Many LLM calls per article |
| Library MCP server | 2 | Ours (`mcp/library/`, Python, streamable HTTP) | ours | kiwix, SearXNG, Nextcloud | One set of research tools (`wiki_search`, `wiki_article`, `web_search`, `save_document`) for every client: Open WebUI (MCP connection; supported in pinned v0.11.4), course builder, STORM, desktop app |
| Learn: courses | 4 | Owner's course builder (own repo, name TBD) | owner's | library MCP, LLM API (Ollama `/v1` on DS9 or cloud), Docling, Canvas LMS | MCP- and API-driven; this repo adds config only |
| Textbook conversion | 3 | Docling | MIT | — | OpenStax PDFs → Markdown → ZIM |
| My Wiki | 4 | Markdown source + nightly ZIM served by kiwix (proposed) | ours | kiwix, Nextcloud | Decide in Phase 4 |
| Atlas | 5 | Protomaps PMTiles + MapLibre GL JS | BSD-3 (MapLibre), BSD (Protomaps tools); OSM data ODbL | kiwix geo search | Map coverage decided in Phase 5 |
| Kolibri (optional) | 5 | `learningequality/kolibri` | MIT | — | Only if Learn + textbooks don't cover it |
| Desktop app | 6 | Tauri | MIT / Apache-2.0 | everything above | Aero styling, original assets only |

## Diagram

```
                   LAN clients / (Phase 6) Aero desktop app (Tauri)
                                   │
                        ┌──────────▼───────────┐
                        │ Nginx Proxy Manager  │  internal hostnames
                        └──┬──────┬──────┬───┬─┘
       ┌───────────────────┘      │      │   └──────────────────┐
       ▼                          ▼      ▼                      ▼
 ┌─────────────── service host (BIND_ADDR) ──────────────┐  ┌─────────────────────┐
 │ ┌────────────┐   ┌────────┐   ┌──────────┐   ┌───────┐ │  │ Nextcloud           │
 │ │ Open WebUI │   │  Vane  │   │  kiwix-  │   │SearXNG│ │  │  + Euro-Office      │
 │ │   :3000    │   │ :3001  │   │  serve   │   │ :8081 │ │  │  Document Server    │
 │ └─┬──┬───┬───┘   └─┬───┬──┘   │  :8080   │   └──▲─▲──┘ │  └─────────▲───────────┘
 │   │  │   │         │   └──────┼──────────┼──────┘ │    │            │
 │   │  │   └─ JSON web search ──┼──────────┼────────┘    │            │
 │   │  └── tools: /search, /raw (Phase 2) ─┘             │            │
 │   └───── save .md/.docx to Nextcloud folder (Phase 2) ─┼────────────┘
 │   │            │                                        │
 │   │   ZIM_DIR ─► kiwix (read-only)                      │
 └───┼────────────┼────────────────────────────────────────┘
     │ Ollama API │
     ▼            ▼
 ┌──────────────────────────┐
 │ DS9: Ollama :11434 (GPU) │
 └──────────────────────────┘
```

Principle: the AI reaches the encyclopedia **only** through kiwix-serve's
full-text search and article endpoints, called as tools at question time.
There is no vector index of ZIM content.

## Integrations

| From | To | How | Config |
|---|---|---|---|
| Open WebUI | Ollama (DS9) | Ollama HTTP API | `OLLAMA_BASE_URL` |
| Open WebUI | SearXNG | Built-in web search, JSON | `ENABLE_WEB_SEARCH=true`, `WEB_SEARCH_ENGINE=searxng`, `SEARXNG_QUERY_URL=http://searxng:8080/search?q=<query>` (persistent config: first start only) |
| Vane | SearXNG | JSON search | `SEARXNG_API_URL=http://searxng:8080` |
| Vane | Ollama (DS9) | Ollama API; models picked in Vane's first-run setup | `OLLAMA_BASE_URL` |
| Library MCP `wiki_search` (Phase 2) | kiwix | `GET /search?books.name=<ZIM name>&pattern=<q>&format=xml&pageLength=<n>` → RSS `<item>`s (title, link, description snippet, book, wordCount). `pageLength` ≤ 140; multi-ZIM search must be one language. ZIM name = filename without `.zim`, **not** the catalog `<name>` (book name) | `KIWIX_URL=http://kiwix:8080` |
| Library MCP `wiki_article` (Phase 2) | kiwix | `GET /raw/<ZIM name>/content/<path>` (public API, unprocessed) | same |
| Library MCP `web_search` (Phase 2) | SearXNG | `GET /search?q=<q>&format=json` | `SEARXNG_URL=http://searxng:8080` |
| Library MCP `save_document` (Phase 2) | Nextcloud | Save `.md`/`.docx` to a Nextcloud folder (method — WebDAV vs. mounted folder — is a Phase 2 Decide item) | TBD |
| Nextcloud | Euro-Office | Nextcloud's office integration (owner-managed) | `EUROOFFICE_URL`, `EUROOFFICE_JWT_SECRET` |
| Nginx Proxy Manager | all published ports | HTTP proxy with internal hostnames | `BIND_ADDR`, ports; `SEARXNG_BASE_URL`, `OPEN_WEBUI_PUBLIC_URL` |
| `scripts/healthcheck.sh` | everything above | HTTP checks | `stack/.env` |

## Pinned versions

"Tag verified" = tag and digest resolved from the registry. "Runs" = started
and passed its health check. Update the last column when verified on the
service host.

| Service | Tag | Index digest | Tag verified | Runs (sandbox) | Runs (service host) |
|---|---|---|---|---|---|
| kiwix | `3.8.2` | `sha256:e478554a9920412eeb5ce1d73f24e4b28445ebed233187cdd03c623c32be46a5` | 2026-09-29 | not tested (layer download blocked) | — |
| searxng | `2026.9.29-4e2c1ea7f` | `sha256:3284e8900e9b3e5df284ae8c48a26851ae2eff6f99b4b0b18ec3da5a4d9095c3` | 2026-09-29 | **yes** — healthy, JSON 200 with our settings | — |
| open-webui | `v0.11.4` | `sha256:9591b13f13843c7721c2b8eaf7382846c81b3ffe126526d1888d1fed50c6a33f` | 2026-09-29 | not tested (layer download blocked) | — |
| vane | `slim-v1.12.2` | `sha256:d2878cf9c91962aa3fc053b59bc9b89adcbdcaeb7ee36b54906e853464b2c190` | 2026-09-29 (Docker Hub API) | not tested (pull rate-limited) | — |
| Ollama (DS9, external) | owner-managed | — | — | — | — |
| Euro-Office (external) | upstream image, owner-managed | — | — | — | — |

## Tools (Open WebUI)

Filled in during Phase 2.

| Tool | File | Calls | Purpose | Tests |
|---|---|---|---|---|
| | | | | |
