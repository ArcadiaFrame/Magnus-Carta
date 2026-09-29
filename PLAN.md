# PLAN — encarta-stack (internal codename)

The forward procedure. Work top to bottom; tick boxes in the same commit as
the work. Items marked **Decide:** are the owner's call and block the steps
after them in that phase.

Status: **Phase 1 in progress** — stack config, scripts and docs done and
tested in a sandbox; waiting to run on the service host.

---

## Phase 0 — Plan and document

- [x] CLAUDE.md, PLAN.md, README.md, .gitignore
- [x] docs/ARCHITECTURE.md, docs/CONTENT.md, docs/OPERATIONS.md
- [x] Draft `stack/docker-compose.yml`, `stack/.env.example`, `stack/searxng/settings.yml`
- [x] Check image names, ports and APIs against upstream (2026-09-29)

---

## Phase 1 — Core stack running with a tiny test ZIM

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

## Phase 2 — Open WebUI tools and the research preset

### Decisions
- [x] Document path: saved files go to a **Nextcloud folder** and open in Euro-Office from Nextcloud.
- [ ] **Decide:** How tools write into Nextcloud — WebDAV with a Nextcloud app password for a dedicated user (recommended; no shared mounts), or a folder mounted from the Nextcloud host? Which folder?
- [ ] **Decide:** Export formats — `.md`, `.docx`, or both? A `.docx` template (styles/letterhead)?
- [ ] **Decide:** Citation style — inline links, footnotes, or APA/MLA?
- [ ] **Decide:** Default search scope once there are many ZIMs — all English ZIMs, per edition, or chosen per chat?
- [ ] **Decide:** Web search default in the preset — off (offline feel) or on?

### Steps
- [ ] `tools/wiki_search.py`: kiwix `/search` (XML/RSS) → titles, snippets, URLs. Valves: `KIWIX_URL`, default ZIM names, `pageLength`.
- [ ] `tools/wiki_article.py`: kiwix `/raw/<ZIM name>/content/<path>` → cleaned Markdown (drop navboxes/refs), token-budget truncation, source + license line.
- [ ] `tools/web_search.py`: SearXNG JSON; or decide the built-in web search is enough.
- [ ] `tools/save_document.py`: write chat/answer as `.md` / `.docx` with a Sources section into the Nextcloud folder; return the Nextcloud link that opens it in Euro-Office.
- [ ] Research model preset in Open WebUI, named after `PRODUCT_NAME` (no Microsoft names): system prompt (encyclopedia tone, wiki first, web second, always cite), tools attached. Export its JSON to `presets/`.
- [ ] Tests for each tool (pytest; kiwix against the Dev set, SearXNG and Nextcloud mocked).
- [ ] Fill the Tools table in ARCHITECTURE.md.

**Done when:** in the research preset, a question gets an answer citing Dev-set articles, and "save this" produces a file that opens in Euro-Office from Nextcloud.

---

## Phase 3 — Content editions and download/update scripts

### Decisions
- [ ] **Decide:** Languages — English only, or others?
- [ ] **Decide:** Which edition to install first (disk is not a constraint — see docs/CONTENT.md).
- [ ] **Decide:** Include non-commercial (NC) content (LibreTexts, Khan Academy, CK-12)? Assumed yes for home use.
- [ ] **Decide:** OpenStax as PDFs, or converted to ZIM so it is searchable through kiwix?
- [ ] **Decide:** Kolibri — standalone UI only, or also reachable from the AI tools / shell?
- [ ] **Decide:** Update cadence (monthly / quarterly) and whether to keep the previous ZIM for rollback.

### Steps
- [ ] `content/manifests/{dev,k12,undergrad,full}.yaml`: source, URL pattern, license, NC flag, expected size.
- [ ] `scripts/content/fetch.py`: resolve latest dated ZIM from the Kiwix OPDS catalog, resumable download, sha256 verify, atomic swap, restart kiwix.
- [ ] `scripts/content/estimate.py`: disk size of an edition before download.
- [ ] `scripts/content/update.py`: find newer releases, download, swap, prune.
- [ ] OpenStax / LibreTexts fetchers (prefer existing LibreTexts ZIMs).
- [ ] Add Kolibri service (one commit) and `scripts/content/kolibri-import.sh`.
- [ ] Generate `LICENSES-CONTENT.md` from manifests.
- [ ] Update docs/CONTENT.md with real sizes.

**Done when:** `fetch.py --edition k12` installs the K-12 edition unattended and the tools search it.

---

## Phase 4 — The Aero desktop shell (Tauri)

### Decisions
- [x] Naming: "encarta-stack" is internal only; nothing user-facing uses Microsoft names, icons, sounds or fonts. Original artwork, open fonts (e.g. Selawik, OFL).
- [ ] **Decide:** Front-end framework for the Tauri webview (Svelte / Vue / React / plain TS).
- [ ] **Decide:** Does the Ask sidebar talk to Open WebUI's API (keeps its tools and history) or directly to Ollama + our tool code?
- [ ] **Decide:** Atlas scope — world at low zoom (~1 GB) or detailed regional tiles (tens of GB)? (MapLibre GL JS + Protomaps PMTiles of OpenStreetMap data.)
- [ ] **Decide:** Timeline data — extracted from Wikidata (large one-time job) or a curated smaller set?
- [ ] **Decide:** User profiles / parental controls tied to editions (also brings kid-safe SearXNG settings)?
- [ ] **Decide:** Windows installer only, or also Linux/macOS builds? Code-signing?

### Steps
- [ ] Scaffold Tauri app in `shell/`; settings screen for server URLs.
- [ ] Aero theme: glass title bars, ribbon toolbar, original icons.
- [ ] Article view (kiwix content in our chrome; TOC, related, print, attribution).
- [ ] Ask sidebar grounded on the open article.
- [ ] Research Organizer: collect articles, quotes, chat snippets; export to `.docx` → Nextcloud → Euro-Office.
- [ ] Quiz mode: questions generated from an article; local scores.
- [ ] Atlas: offline map, place search → articles.
- [ ] Timeline: events → articles.
- [ ] Windows installer via Tauri bundler (MSI/NSIS); install/uninstall tested.

### Parking lot (not scheduled)
- [ ] Shared Aero theme between the quill-office desktop app and the stack's shell.
- [ ] quill-office Document Server build to replace the upstream Euro-Office image, so the Aero theme also appears in browser editing.

**Done when:** a Windows PC on the LAN installs the shell and can read, ask, organize, quiz, map and browse the timeline against the homelab stack.
