# PLAN — encarta-stack (internal codename)

The forward procedure. Work top to bottom; tick boxes in the same commit as
the work. Items marked **Decide:** are the owner's call and block the steps
after them in that phase. The why behind it all is in
[docs/VISION.md](docs/VISION.md).

Status: **Phase 1 in progress** — stack config, scripts and docs are done;
waiting to run on the service host.

## Roadmap at a glance

| Phase | Module(s) | Outcome |
|---|---|---|
| 0 | — | Plan and docs ✅ |
| 1 | Reference, Search, Ask | Core stack healthy on the homelab with a test ZIM |
| 2 | Ask, Documents | Cited answers from the library first, then the web; save to Nextcloud |
| 3 | Library | Content packs in tiers, catalog, updates, NAS mirror |
| 4 | Learn | STORM topic wikis and courses with supplementary readings |
| 5 | Atlas, resilience | Offline maps; works with the WAN unplugged; portable copy |
| 6 | Desktop app | The Aero shell over everything |

Every phase keeps the [principles](docs/VISION.md#principles): offline first,
online better; core first; no BS; grounded AI; adaptive; legal and durable.

---

## Phase 0 — Plan and document

- [x] CLAUDE.md, PLAN.md, README.md, .gitignore
- [x] docs/ARCHITECTURE.md, docs/CONTENT.md, docs/OPERATIONS.md, docs/VISION.md
- [x] Draft `stack/docker-compose.yml`, `stack/.env.example`, `stack/searxng/settings.yml`
- [x] Check image names, ports and APIs against upstream (2026-09-29)
- [x] Rescope around Encarta + Library of Alexandria + Project NOMAD + Learn (2026-12-30)

---

## Phase 1 — Core stack (Reference, Search, Ask) with a tiny test ZIM

### Decisions
- [x] Hardware and hosts: service host runs kiwix/SearXNG/Vane/Open WebUI; Ollama stays on DS9 (external).
- [x] Storage: local disk on the service host; backups to Empok Nor.
- [x] Access: bind to LAN IP; Nginx Proxy Manager with internal hostnames; no public exposure yet.
- [x] Euro-Office: separate, with Nextcloud (upstream image); desktop suite is quill-office.
- [x] Models: Apache/MIT preferred, custom OK for personal use; starter `qwen3.5:9b`.
- [x] Open WebUI license accepted.
- [x] SearXNG: safe_search 0, default engines.
- [ ] **Decide:** User-facing product name (placeholder `PRODUCT_NAME`; never "Encarta").
- [ ] **Decide:** Service host name and LAN IP; DS9's LAN address (fill `stack/.env`).
- [ ] **Decide:** Internal hostnames for NPM (e.g. `wiki.`, `search.`, `chat.`, `ask.` under your LAN domain).

### Steps
- [x] Remove Ollama from compose; point Open WebUI and Vane at `OLLAMA_BASE_URL` (DS9).
- [x] Bind published ports to `BIND_ADDR` (required variable).
- [x] SearXNG: safe_search 0, neutral instance name, IPv4 bind fix; runs healthy with our settings (sandbox).
- [x] Compose `healthcheck:` blocks (kiwix, SearXNG, Vane; Open WebUI built in).
- [x] Pin tags + digests (`.env.example`, ARCHITECTURE.md "Pinned versions").
- [x] `scripts/fetch-dev-set.sh`: newest dated release, resumable, sha256 (.sha256 → .meta4 fallback), atomic install, prune old (tested against a mock mirror).
- [x] `scripts/healthcheck.sh`: end-to-end checks incl. DS9 model and Euro-Office (tested against SearXNG + mocks).
- [ ] On the service host: create `stack/.env`, run `fetch-dev-set.sh`.
- [ ] Bring up one service at a time: searxng → kiwix → open-webui → vane.
- [ ] kiwix: library lists the Dev set; search returns results.
- [ ] open-webui: chat with `qwen3.5:9b` on DS9; built-in SearXNG web search works.
- [ ] vane: first-run setup with Ollama on DS9; answers using SearXNG.
- [ ] `scripts/healthcheck.sh` passes (Euro-Office once its URL is in `.env`).
- [ ] Record "Runs (service host)" dates in ARCHITECTURE.md "Pinned versions".
- [ ] NPM proxy hosts for all four services (Open WebUI needs websockets).
- [ ] Update "Current state" in CLAUDE.md.

### Follow-up (before any public exposure)
- [ ] Cloudflare Access policies for each hostname **before** adding any of them to the Cloudflare Tunnel. Until then: LAN only.
- [ ] Backup job to Empok Nor (transport + schedule), then test a restore.

**Done when:** on the service host, `docker compose up -d` from a clean checkout plus `.env` brings up all four services healthy with pinned tags, and `scripts/healthcheck.sh` passes.

---

## Phase 2 — Ask: grounded answers, offline first

Open WebUI answers from the library first and the web second, always with
citations, and saves results to Nextcloud. The research tools are built
**once, as one MCP server** (the "library MCP"), so Open WebUI, the course
builder, STORM and the desktop app all use the same tools.

### Decisions
- [x] Document path: saved files go to a **Nextcloud folder** and open in Euro-Office from Nextcloud.
- [x] Tools are **one MCP server** (`mcp/library/`) shared by every client; Open WebUI v0.11.4 already connects to MCP servers.
- [x] Nextcloud writes: **WebDAV with an app password** for a dedicated Nextcloud user.
- [ ] **Decide:** Name of that Nextcloud user and the target folder (suggested: user `library-bot`, folder `Research/`, shared with you).
- [x] Export formats: **both** `.md` (plain-text source the library can re-index) and `.docx` (opens in Euro-Office and quill-office).
- [x] Citation style: **numbered** `[1]` markers in the text plus a **Sources** list (title, link, library or web, license). Same in chat answers and saved documents.
- [ ] **Decide:** Keep Vane? Owner's experience: sometimes brilliant, sometimes frustrating. Settle it with the bake-off step below, then keep one web-answer tool (one tool per job). Vane is not used as a STORM source either way.

### Steps
- [ ] `mcp/library/`: one MCP server (Python, streamable HTTP), added to compose as its own service, with these tools:
  - `wiki_search`: kiwix `/search` (XML/RSS) → titles, snippets, links over the installed packs. Settings: `KIWIX_URL`, default ZIMs, `pageLength`.
  - `wiki_article`: kiwix `/raw/<ZIM name>/content/<path>` → clean Markdown (no navboxes or reference lists), cut to a token budget, with source + license line.
  - `web_search`: SearXNG JSON, used only after the library and only when online.
  - `save_document`: answer or chat → `.md` + `.docx` with numbered citations and a Sources section → Nextcloud folder over WebDAV; returns the link that opens it in Euro-Office.
- [ ] Online/offline awareness: the server reports whether the web is reachable, and answers say which sources they used.
- [ ] Register the library MCP in Open WebUI (Admin → MCP connection); turn off Open WebUI's built-in web search if `web_search` replaces it (one tool per job).
- [ ] Research preset in Open WebUI, named after `PRODUCT_NAME`: library first, web second, always cite, say "not found" instead of guessing. JSON exported to `presets/`.
- [ ] Tests for each tool (pytest; kiwix against the Dev set; SearXNG and Nextcloud mocked), plus one MCP client round trip.
- [ ] Vane bake-off: the same 10–15 real questions (mix of factual, how-to, current events) in Vane and in the Open WebUI research preset with web search on. Score each answer for correctness, citation quality, speed and "frustration" (wrong focus, ignored sources, refusals). Record results in `docs/evaluations/vane.md`; drop whichever loses unless it clearly wins at something.
- [ ] Fill the Tools table in ARCHITECTURE.md.

**Done when:** with the WAN unplugged, a question gets an answer citing library articles; with it connected, web sources are added and labelled; "save this" produces a file that opens in Euro-Office from Nextcloud.

---

## Phase 3 — Library: packs, tiers and a catalog

NOMAD-style adaptivity with Library-of-Alexandria care: content comes in packs
(topics) and tiers (depth), every item is in the catalog, and the whole thing
can be rebuilt from the catalog alone. Pack contents and sizes: [docs/CONTENT.md](docs/CONTENT.md).

### Decisions
- [x] First install: the **Home default** profile (~155–165 GB): Core Comprehensive, everything else Standard.
- [x] Languages: **English only**.
- [x] Media: **no bulk video** (no TED, no YouTube channel archives); text and pictures only. Audiobooks not planned.
- [x] **Fully open content only:** no NC/ND items (drops LibreTexts, wikiHow, Khan Academy, CK-12, OpenStax NC titles). The fetch script refuses items flagged NC.
- [x] Updates are **manual only**: nothing downloads until the owner runs `update`. It shows what is newer and the disk needed, keeps the previous version until the new one passes checksum and health check, then removes it.

### Steps
- [ ] `content/manifests/<pack>.yaml`: per item: ZIM/book id, tier, source URL pattern, license, NC flag, expected size. Seeded from NOMAD's curated lists (Apache-2.0, attributed).
- [ ] `scripts/content/fetch.py`: install a pack/tier: resolve the newest release from the Kiwix catalog, show the disk estimate, resumable download, sha256 verify, atomic swap, restart kiwix. Replaces `fetch-dev-set.sh`.
- [ ] `scripts/content/update.py`: run by hand; lists newer releases and disk needed, downloads after confirmation, verifies, swaps, then prunes the old version.
- [ ] Catalog: `content/catalog.json` generated from what is installed (source, version, checksum, license, date) plus `LICENSES-CONTENT.md`.
- [ ] Mirror the library and catalog to Empok Nor; prove a rebuild from the catalog alone.
- [ ] Textbooks not on Kiwix (OpenStax): PDF → Markdown with **Docling** (MIT; already used by the course builder) → packed into a ZIM, so kiwix searches them and the course builder and STORM can cite them. **Decide** if PDF-only is enough instead.
- [ ] Ebooks beyond ZIMs: **Decide** later whether Calibre-Web earns a place, or Gutenberg/Wikisource ZIMs are enough (no-BS check).
- [ ] Update docs/CONTENT.md with measured sizes.

**Done when:** `fetch.py --pack core --tier comprehensive` (and the others) install unattended, the Ask tools search them, the catalog matches the disk, and the NAS copy restores.

---

## Phase 4 — Learn: topic wikis and courses

Turn the library into teaching. STORM writes a cited Wikipedia-style article
on any topic; the owner's course builder turns textbooks into courses with
supplementary readings. Both draw on the library first and the web when online.

### Decisions
- [x] Course builder (owner's project): an MCP- and API-driven app that calls an LLM, uses **Docling** to read textbooks and documents, and operates **Canvas LMS** and other connected services.
- [ ] **Decide:** Course builder repo name, and where it runs (service host container, DS9, a desktop)?
- [ ] **Decide:** Which LLM it uses here: Ollama on DS9 through its OpenAI-compatible `/v1` API, a cloud model when online, or either per job?
- [x] Canvas: **self-hosted on the homelab**, as its own deployment (like Nextcloud), not in our compose file. Courses therefore work on the LAN with the WAN down.
- [x] Canvas is already running on the homelab.
- [ ] **Decide:** Canvas's LAN URL (`CANVAS_URL`), needed when the course builder is connected.
- [ ] **Decide:** Model power for long jobs. STORM makes many LLM calls; on DS9's T1000 (4 GB VRAM) a 9B model runs partly on CPU and an article may take a long time. Options: accept slow overnight jobs, use a smaller model for drafting steps, add GPU later, or allow a cloud LLM for these jobs only, when online (opt-in).
- [ ] **Decide:** Where topic wikis live: Markdown in Nextcloud, a wiki app, or packed into a ZIM so kiwix serves and searches them next to Wikipedia (recommended: Markdown as the source, plus a nightly ZIM).
- [ ] **Decide:** STORM (one-shot article) only, or also Co-STORM (you steer the research live)?

### Steps
- [ ] `learn/kiwix_rm.py`: a STORM retriever (dspy `Retrieve`) over kiwix search + article fetch, so STORM can research offline. STORM already ships a SearXNG retriever for online use.
- [ ] `learn/storm` service: STORM (MIT, `knowledge-storm`) with Ollama on DS9; retrievers: kiwix always, SearXNG when online. Starting point: upstream example `run_storm_wiki_ollama_with_searxng.py`.
- [ ] Job runner: request a topic → queued job → article with citations saved as Markdown (+ the source list) to "My Wiki".
- [ ] "My Wiki" served and searchable (per the decision above).
- [ ] Course builder connects to the **library MCP** (Phase 2) as one more MCP server: supplementary readings come from the library (kiwix, textbooks) first, then the web, with citations. Its code stays in its own repo; this repo adds only config and docs.
- [ ] Optional: also export finished courses (Markdown or IMS Common Cartridge) into the library, so their text is searchable by the library MCP and STORM and survives if Canvas is down. Not required for offline use, since Canvas is on the LAN.
- [ ] Ask can hand off: "write me a wiki page on this" / "make this a course".
- [ ] Tests: KiwixRM against the Dev set; a short STORM run end to end with a small model.

**Done when:** with the WAN unplugged, requesting a topic produces a cited article in My Wiki from library sources, and a textbook becomes a course with readings.

---

## Phase 5 — Atlas and resilience

### Decisions
- [ ] **Decide:** Map coverage: your region in detail, the US (~20 GB via NOMAD's regional PMTiles), or the world at low zoom?
- [ ] **Decide:** Portable "lifeboat" copy (Core + Practical Essential, i.e. basics/DIY/health + maps on a USB SSD or laptop that runs without the homelab)? Yes/no.
- [ ] **Decide:** Kolibri: add it (text/interactive channels only, e.g. PhET, given no bulk video), or do Learn + textbooks cover it? Recommendation: skip unless progress tracking is wanted.

### Steps
- [ ] Maps module: PMTiles served locally + MapLibre viewer; place search; geotagged articles via kiwix's geo search (`latitude`/`longitude`/`distance`).
- [ ] WAN-unplugged test: every module's offline path works; online-only parts fail gracefully with a clear message.
- [ ] Backups: scheduled job to Empok Nor, restore tested.
- [ ] Lifeboat copy (if chosen): build script + a one-command start.

**Done when:** the unplugged test passes end to end and a restore from Empok Nor works.

---

## Phase 6 — Desktop app (Tauri, Aero style)

### Decisions
- [x] Naming: "encarta-stack" is internal only; nothing user-facing uses Microsoft names, icons, sounds or fonts. Original artwork, open fonts (e.g. Selawik, OFL).
- [ ] **Decide:** Front-end framework for the Tauri webview (Svelte / Vue / React / plain TS).
- [ ] **Decide:** Does the Ask sidebar talk to Open WebUI's API (keeps its tools and history) or directly to Ollama + our tool code?
- [ ] **Decide:** Timeline data: from Wikidata (large one-time job) or a curated smaller set?
- [ ] **Decide:** User profiles / parental controls (also brings kid-safe SearXNG settings)?
- [ ] **Decide:** Windows installer only, or also Linux/macOS? Code signing?

### Steps
- [ ] Scaffold Tauri app in `shell/`; settings screen for server URLs; online/offline indicator.
- [ ] Aero theme: glass title bars, ribbon toolbar, original icons.
- [ ] Article view (kiwix content in our chrome; contents, related, print, attribution).
- [ ] Ask sidebar grounded on the open article.
- [ ] Learn: My Wiki and courses; "build a wiki page / course on this".
- [ ] Research Organizer: collect articles, quotes, chat snippets; export `.docx` → Nextcloud → Euro-Office.
- [ ] Quiz mode: questions from an article or course; local scores.
- [ ] Atlas (Phase 5 maps) and Timeline.
- [ ] Windows installer via the Tauri bundler (MSI/NSIS).

### Parking lot (not scheduled)
- [ ] Shared Aero theme between the quill-office desktop app and the stack's shell.
- [ ] quill-office Document Server build to replace the upstream Euro-Office image, so the Aero theme also appears in browser editing.

**Done when:** a Windows PC on the LAN installs the app and can read, ask, learn, organize, quiz, map and browse the timeline against the homelab, online or off.
