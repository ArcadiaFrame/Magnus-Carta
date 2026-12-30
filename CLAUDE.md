# CLAUDE.md — encarta-stack

Base instructions for every session in this repo. Read this first; read other
files only as needed.

## Project summary
**encarta-stack** is the internal codename (repo, compose project, docs) for a
self-hosted reference library and AI research workstation on a Docker homelab:
**offline first, better online**. It combines Encarta (one trustworthy,
browsable place for general knowledge), the Library of Alexandria (a durable,
cataloged copy of openly licensed knowledge) and Project NOMAD (adaptive
content packs, practical knowledge, maps, works with the WAN down), plus a
**Learn** layer: STORM topic wikis and the owner's course builder. The why is
in `docs/VISION.md`. The user-facing product name is **still to be chosen**
(placeholder: `PRODUCT_NAME`) and is never "Encarta".

Running now (Phase 1 config):
- **kiwix-serve** — offline Wikipedia and other ZIM files, full-text search
- **SearXNG** — private metasearch (JSON output enabled)
- **Vane** (formerly Perplexica) — AI web search; kept or dropped by a Phase 2 bake-off
- **Open WebUI** — local AI chat, with our tools
- **Ollama** — *external*, already running on DS9; not in our compose file
- **Canvas LMS** — *external*, self-hosted and already running on the
  homelab as its own deployment; operated by the owner's course builder (Phase 4)
- **Euro-Office Document Server** — *external*, upstream image running with the
  owner's Nextcloud; we only connect to it. The desktop office suite is the
  owner's fork **quill-office** (`github.com/____/quill-office`), also external

Planned: content packs + catalog (Phase 3), STORM + course builder (Phase 4),
offline maps (Phase 5), Tauri "Aero" desktop app (Phase 6).

## Repo map
```
CLAUDE.md                 this file: rules, current state, decisions log
PLAN.md                   phases with checkboxes and "Decide:" items
README.md                 short overview
docs/ARCHITECTURE.md      services, diagram, integrations, pinned versions, tools
docs/VISION.md            the why: three ideas, principles, modules
docs/CONTENT.md           packs × tiers, sources, licenses, disk sizes
docs/evaluations/         side-by-side tool tests (e.g. Vane bake-off, Phase 2)
docs/OPERATIONS.md        add/remove/swap/update services, content, models, health, backups
stack/docker-compose.yml  the stack
stack/.env.example        every variable (copy to stack/.env, git-ignored)
stack/searxng/settings.yml
mcp/library/              library MCP server: research tools for every client (Phase 2)
presets/                  Open WebUI model presets (Phase 2)
content/manifests/        pack manifests (Phase 3)
scripts/                  fetch-dev-set.sh, healthcheck.sh; later content scripts
learn/                    STORM retriever + jobs, course builder config (Phase 4)
shell/                    Tauri Aero desktop app (Phase 6)
stack/data/               runtime data — git-ignored
```

## Rules
1. **Never commit** ZIM files, model weights, Docker volumes/data, exports,
   databases or secrets (`.env`). `.gitignore` covers them — don't weaken it.
2. **One component per change.** One service, tool or script per commit.
3. **Pin images once working.** Candidate tags live in `.env.example`; after a
   tag is verified, record tag + digest in ARCHITECTURE.md "Pinned versions".
   No `:latest` in a working `.env`.
4. **Update docs in the same commit** as the change (ARCHITECTURE tables,
   PLAN checkboxes, "Current state" below, decisions log).
5. **Wiki access is a tool, not an index.** The AI reaches ZIM content only
   through kiwix-serve `/search` and `/raw` calls at question time. Never
   build a full vector index of ZIM content.
6. **License check** before adding any component, model or content source:
   it must allow self-hosting; record it in ARCHITECTURE.md or CONTENT.md.
   Flag non-OSI or non-commercial terms to the owner.
7. **Verify against current upstream docs**, not memory, for image names,
   ports, env vars and APIs. Note the check date.
8. **External services stay external.** Euro-Office (with the owner's
   Nextcloud), Ollama (on DS9) and Canvas LMS are connected by URL/secret
   only; never vendor, build, modify or add them to our compose file.
9. **No Microsoft names or assets in anything user-facing.** "encarta-stack"
   is an internal codename only. UI text, presets, SearXNG instance name,
   installer, icons, sounds and fonts must not use "Encarta", "Windows",
   "Office" or Microsoft artwork. Evoke the Aero style with original work and
   openly licensed fonts/icons.
10. **Stop for review** at the end of each phase and whenever a "Decide:" item
   blocks progress.
11. **Openly licensed or public-domain content only.** No shadow libraries
    (LibGen, Anna's Archive, Z-Library, Sci-Hub) or scraped copyrighted
    material, whatever the scale ambition. Every item goes in the catalog.
12. **No BS.** One tool per job; a new module must do something nothing in
    the stack already does. No telemetry, no filler dashboards, no AI answer
    without citations; "not found" beats a guess. Offline path first, online
    as an enhancement that is labelled as such.
13. **Save tokens:** `grep`/`rg` for what you need instead of reading large
    files or logs whole; read files in ranges; never open ZIMs or model files.

## End-of-session checklist
- [ ] `docker compose -f stack/docker-compose.yml config -q` passes (with a `.env`)
- [ ] Scripts: `shellcheck`; Python: `ruff check` and `pytest` (once they exist)
- [ ] `git status` shows no data, models, ZIMs or secrets staged
- [ ] PLAN.md boxes ticked; ARCHITECTURE/CONTENT/OPERATIONS updated
- [ ] "Current state" below updated; decisions log appended
- [ ] Committed and pushed

## Current state
*Updated 2026-12-30.*
- **Rescoped 2026-12-30:** roadmap is now Phases 0–6 (Ask → Library → Learn →
  Atlas/resilience → desktop app); see `docs/VISION.md` and PLAN.md.
- **Phase 1 in progress.** Owner answered the Phase 1 decisions (see log).
- Compose file: kiwix, SearXNG, Open WebUI, Vane; Ollama external on DS9;
  ports bind to `BIND_ADDR`; health checks; tags pinned with digests.
- Tested in a sandbox only: SearXNG runs healthy with our settings;
  `fetch-dev-set.sh` and `healthcheck.sh` pass against mocks. kiwix, Open
  WebUI and Vane images could not be downloaded in the sandbox (proxy/rate
  limit) — their tags/digests are verified, but they have not run yet.
- Nothing has run on the service host. Next: owner fills `stack/.env`
  (host IP, DS9 URL, secrets) and runs the remaining Phase 1 steps in PLAN.md.
- Open placeholders: product name (`PRODUCT_NAME`), service host name/IP,
  DS9 address, quill-office GitHub owner, course builder repo name,
  Canvas URL.
- PR ArcadiaFrame/Magnus-Carta#1 (this work → `main`) is open, not merged.

## Decisions log
| Date | Decision | Why |
|---|---|---|
| 2026-09-29 | Retrieval through kiwix-serve search/article tools; no vector index of ZIMs | Full Wikipedia embeddings are huge and stale; kiwix already has a full-text index |
| 2026-09-29 | Euro-Office stays external, connected by URL + JWT | Separate project (see Office suite entry below) |
| 2026-09-29 | Compose lives in `stack/`; runtime data in `stack/data/` (configurable) | Keeps repo root for docs/code |
| 2026-09-29 | ~~Host ports bind to `127.0.0.1` by default~~ — superseded below | Safe default until reverse proxy / LAN exposure is decided |
| 2026-09-29 | SearXNG limiter off, no Valkey | Internal-only instance queried by our own services; revisit if exposed |
| 2026-09-29 | Vane uses the slim image with our SearXNG | One SearXNG for the whole stack |
| 2026-09-29 | **Naming:** "encarta-stack" is the internal codename only; user-facing product name TBD (`PRODUCT_NAME`); no Microsoft names or assets in anything user-facing (rule 9) | Trademarks/copyright; owner's call |
| 2026-09-29 | **Hosts:** kiwix, SearXNG, Vane, Open WebUI run on the service host (`SERVICE_HOST`, TBD). Ollama is **not** in our compose: it already runs on DS9 (OptiPlex 7070, T1000 4 GB GPU, 32 GB RAM) at `OLLAMA_BASE_URL`; Open WebUI and Vane point there | Reuse existing GPU box |
| 2026-09-29 | **Storage:** `DATA_DIR` and `ZIM_DIR` on the service host's local disk (SSD for data); disk size not a constraint. Backups to the NAS "Empok Nor" | Owner's setup |
| 2026-09-29 | **Access:** ports bind to the service host's LAN IP (`BIND_ADDR`). Nginx Proxy Manager (another host) fronts everything with internal hostnames. No public exposure via the Cloudflare Tunnel until Cloudflare Access policies exist (Phase 1 follow-up) | LAN-only until auth is in front |
| 2026-09-29 | **Euro-Office:** runs separately with the owner's Nextcloud. Phase 2 document path = Nextcloud: saved files go to a Nextcloud folder and open in Euro-Office from there. Owner sets Document Server URL + JWT in `.env` | Reuse existing Nextcloud integration; no custom connector |
| 2026-09-29 | **Models:** Apache/MIT weights preferred; custom licenses (Llama, Gemma, …) allowed for personal use. Starter model `qwen3.5:9b` (already on DS9) | Owner's call |
| 2026-09-29 | **Open WebUI license accepted** (single household, far under the 50-user branding threshold) | Owner's call |
| 2026-09-29 | **SearXNG:** safe_search 0, default engines. Kid-safe settings come later with per-user profiles | Owner's call |
| 2026-09-29 | SearXNG listens on IPv4 (`GRANIAN_HOST=0.0.0.0`) | Image default `::` fails on hosts/networks without IPv6 (reproduced in test) |
| 2026-09-29 | Vane pinned to the latest *tagged* release `slim-v1.12.2`, not `slim-latest` | `slim-latest` carries untagged builds |
| 2026-09-29 | **Office suite:** desktop app uses the owner's fork **quill-office** (`github.com/____/quill-office`). Server-side Document Server uses the **upstream Euro-Office image** for now (with Nextcloud). Later we may build a quill-office Document Server so the Aero theme also appears in browser editing (Phase 6 parking lot) | Owner's call; keep server side on upstream until a themed build exists |
| 2026-09-29 | Health check parses the ZIM name from the catalog entry's `/content/<name>` link, not `<name>` | kiwix `/search` needs the ZIM name; catalog `<name>` is the book name |
| 2026-09-29 | **Cloud sessions validate config only** (`docker compose config -q`, shellcheck, ruff, pytest). No sandbox container runs; real verification happens on the service host | Owner's call; the sandbox cannot pull most images or reach Kiwix/homelab hosts |
| 2026-12-30 | **Rescope:** Encarta (experience) + Library of Alexandria (durable, cataloged collection) + Project NOMAD (offline-first, adaptive packs, practical knowledge, maps) + Learn layer. Offline first, good online features; core encyclopedic knowledge and grounded AI first; no BS | Owner's direction |
| 2026-12-30 | **Borrow from NOMAD, don't run it.** Keep one compose file; add NOMAD-style modules ourselves; seed pack manifests from NOMAD's curated lists (Apache-2.0, credited; name/logo not used) | NOMAD's Command Center manages Docker itself via docker.sock, uses `:latest` images and duplicates Open WebUI |
| 2026-12-30 | Content as **packs × tiers** (Essential / Standard / Comprehensive) replaces K-12/Undergraduate/Full editions | Adaptive like NOMAD; audiences map onto packs |
| 2026-12-30 | Openly licensed / public-domain content only; no shadow libraries (rule 11) | Legal and durable library |
| 2026-12-30 | **No bulk video.** No TED, no YouTube channel archives (NOMAD's prepper series, Learning Self-Reliance); images inside ZIMs stay; audiobooks not planned. Practical pack refocused on **back to basics, DIY and skills** (repair, how-to, food and growing, low-tech, basic health); military-science books dropped | Owner: likes basics/DIY/skills, sees no point hosting lots of video |
| 2026-12-30 | **Learn layer:** STORM / Co-STORM (Stanford OVAL, MIT) for topic wikis, with a kiwix retriever we write plus STORM's built-in SearXNG retriever, on Ollama (DS9). Owner's course builder integrated as its own module | Owner's direction; STORM ships an Ollama + SearXNG example |
| 2026-12-30 | **Vane is not a STORM source.** STORM uses kiwix (our retriever) and SearXNG (built in). Keep-or-drop Vane is decided by a Phase 2 bake-off against the Open WebUI research preset | Vane's API returns an AI-written answer; as a source it would break STORM's citations, and its raw sources mostly repeat SearXNG at extra LLM cost. Owner finds Vane inconsistent |
| 2026-12-30 | **Course builder** (owner's own project, separate repo): MCP- and API-driven, calls an LLM, uses Docling for documents, operates Canvas LMS and other services. Integrated by connecting it to our library MCP; its code is not vendored here | Owner's description |
| 2026-12-30 | **Canvas LMS is self-hosted on the homelab and already running**, as its own deployment (external to our compose, like Nextcloud). Course export into the library becomes optional | Owner's call; on the LAN, courses keep working with the WAN down |
| 2026-12-30 | **Phase 2 shape:** research tools are one library MCP server for every client; saved research goes to Nextcloud over WebDAV (dedicated user + app password) as both `.md` and `.docx`; citations are numbered `[1]` with a Sources list (title, link, library/web, license) | Owner's call on the recommended options |
| 2026-12-30 | **Phase 3 content:** first install = Home default profile; English only; **fully open content only** (no NC/ND: LibreTexts, wikiHow, Khan Academy, CK-12 out); updates **manual only**, keeping the previous version until the new one checks out | Owner's call |
