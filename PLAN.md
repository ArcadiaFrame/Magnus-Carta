# PLAN — encarta-stack

The forward procedure. Work top to bottom; tick boxes in the same commit as
the work. Items marked **Decide:** are the owner's call and block the steps
after them in that phase.

Status: **Phase 0 done (planning docs). Waiting on Phase 1 "Decide" answers.**

---

## Phase 0 — Plan and document

- [x] CLAUDE.md, PLAN.md, README.md, .gitignore
- [x] docs/ARCHITECTURE.md, docs/CONTENT.md, docs/OPERATIONS.md
- [x] Draft `stack/docker-compose.yml`, `stack/.env.example`, `stack/searxng/settings.yml`
- [x] Check image names, ports and APIs against upstream (2026-09-29)

---

## Phase 1 — Core stack running with a tiny test ZIM

### Decisions
- [ ] **Decide:** Host hardware — CPU, RAM, disk, and GPU (none / NVIDIA / AMD / Intel)? Sets the Ollama setup and model sizes.
- [ ] **Decide:** Where do `DATA_DIR` and `ZIM_DIR` live (local SSD, ZFS pool, NAS)? Full edition needs up to ~500 GB.
- [ ] **Decide:** Access — host-only behind a reverse proxy (which: Traefik, Caddy, Nginx Proxy Manager?) or ports open on the LAN? Remote access via VPN?
- [ ] **Decide:** Where is Euro-Office running (same Docker host or another machine), and what are its URL and JWT secret?
- [ ] **Decide:** Starter models for Ollama (e.g. one ~7–8B chat model, one small fast model). Is a custom-license model (Llama, Gemma) acceptable, or Apache/MIT weights only (e.g. Qwen, Mistral)?
- [ ] **Decide:** Accept Open WebUI's license (BSD-3 + branding clause; branding may be changed only with ≤50 users/30 days or permission)?
- [ ] **Decide:** SearXNG safe-search level (0/1/2) and which engines to enable.

### Steps
- [ ] Create `stack/.env` from the example; generate secrets.
- [ ] `scripts/fetch-dev-set.sh`: download the Dev set ZIMs with resume + sha256 check.
- [ ] Bring up one service at a time, in order: kiwix → searxng → ollama → open-webui → vane. One commit each.
- [ ] kiwix: library page lists the ZIM; `/search?...&format=xml` returns results.
- [ ] searxng: `/search?q=test&format=json` returns JSON.
- [ ] ollama: pull the chosen models.
- [ ] open-webui: chat works with an Ollama model; built-in SearXNG web search works.
- [ ] vane: complete first-run setup with Ollama; answers a question using SearXNG.
- [ ] Euro-Office: `/healthcheck` reachable from the stack's host.
- [ ] Add compose `healthcheck:` blocks and `scripts/healthcheck.sh`.
- [ ] Pin every image to a verified tag (+ digest) in `.env.example` and ARCHITECTURE.md.
- [ ] Update "Current state" in CLAUDE.md.

**Done when:** `docker compose up -d` from a clean checkout plus `.env` brings up all five services healthy, with pinned tags.

---

## Phase 2 — Open WebUI tools and the "Encarta" preset

### Decisions
- [ ] **Decide:** How exported files open in Euro-Office. The Document Server is an editor engine, not a file browser; it needs a host that gives it a file URL + save callback. Options: (a) small connector service in this repo serving `exports/`, (b) Nextcloud/Seafile integration, (c) WOPI if your fork supports it. What does your fork support?
- [ ] **Decide:** Export formats — `.md`, `.docx`, or both? A `.docx` template (styles/letterhead)?
- [ ] **Decide:** Citation style — inline links, footnotes, or APA/MLA?
- [ ] **Decide:** Default search scope once there are many ZIMs — all English ZIMs, per edition, or chosen per chat?
- [ ] **Decide:** Web search default in the preset — off (offline feel) or on?

### Steps
- [ ] `tools/wiki_search.py`: kiwix `/search` (XML) → titles, snippets, URLs. Valves: `KIWIX_URL`, default books, `pageLength`.
- [ ] `tools/wiki_article.py`: kiwix `/raw/<zim>/content/<path>` → cleaned Markdown (drop navboxes/refs), token-budget truncation, source + license line.
- [ ] `tools/web_search.py`: SearXNG JSON; or decide the built-in web search is enough.
- [ ] `tools/save_document.py`: write chat/answer to `/exports` as `.md` / `.docx` with a Sources section.
- [ ] Euro-Office open link per the decision above.
- [ ] "Encarta" model preset in Open WebUI: system prompt (encyclopedia tone, wiki first, web second, always cite), tools attached. Export its JSON to `presets/`.
- [ ] Tests for each tool (pytest; kiwix against the Dev set, SearXNG mocked).
- [ ] Fill the Tools table in ARCHITECTURE.md.

**Done when:** in the Encarta preset, a question gets an answer citing Dev-set articles, and "save this" produces a file Euro-Office opens.

---

## Phase 3 — Content editions and download/update scripts

### Decisions
- [ ] **Decide:** Languages — English only, or others?
- [ ] **Decide:** Which edition to install first, and the disk budget for it (see docs/CONTENT.md).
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
- [ ] **Decide:** Name and look for anything shared outside your home. "Encarta", "Windows" and "Office" are Microsoft trademarks and their icons/sounds/fonts are copyrighted. Keep "Encarta" as a private project name only, and ship original artwork + open fonts (e.g. Selawik, OFL)?
- [ ] **Decide:** Front-end framework for the Tauri webview (Svelte / Vue / React / plain TS).
- [ ] **Decide:** Does the Ask sidebar talk to Open WebUI's API (keeps its tools and history) or directly to Ollama + our tool code?
- [ ] **Decide:** Atlas scope — world at low zoom (~1 GB) or detailed regional tiles (tens of GB)? (MapLibre GL JS + Protomaps PMTiles of OpenStreetMap data.)
- [ ] **Decide:** Timeline data — extracted from Wikidata (large one-time job) or a curated smaller set?
- [ ] **Decide:** User profiles / parental controls tied to editions?
- [ ] **Decide:** Windows installer only, or also Linux/macOS builds? Code-signing?

### Steps
- [ ] Scaffold Tauri app in `shell/`; settings screen for server URLs.
- [ ] Aero theme: glass title bars, ribbon toolbar, original icons.
- [ ] Article view (kiwix content in our chrome; TOC, related, print, attribution).
- [ ] Ask sidebar grounded on the open article.
- [ ] Research Organizer: collect articles, quotes, chat snippets; export to `.docx` → Euro-Office.
- [ ] Quiz mode: questions generated from an article; local scores.
- [ ] Atlas: offline map, place search → articles.
- [ ] Timeline: events → articles.
- [ ] Windows installer via Tauri bundler (MSI/NSIS); install/uninstall tested.

**Done when:** a Windows PC on the LAN installs the shell and can read, ask, organize, quiz, map and browse the timeline against the homelab stack.
