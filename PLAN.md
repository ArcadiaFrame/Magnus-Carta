# Magnus Carta — Project Plan

An offline, self-hosted encyclopedia and AI research workstation in the spirit
of a 2000s multimedia encyclopedia, built entirely from open-source parts and
running on a Docker homelab.

Status: **Phase 0 (planning) complete — awaiting review.**

---

## Guiding principles

1. **Offline first.** Everything except web search (SearXNG / Vane) and model
   downloads must work with the WAN unplugged.
2. **Retrieve, don't embed.** The encyclopedia is queried live through
   kiwix-serve's own full-text index. No vector DB of Wikipedia.
3. **Open source and self-hostable only.** Every component's license must
   allow running it on our own hardware. See the license table below.
4. **Content stays out of git.** ZIMs, models and volumes are downloaded by
   scripts into ignored directories.
5. **Loose coupling.** Each service stays a stock upstream image where
   possible. Our code is glue: tools, scripts, and (later) the desktop shell.
6. **Euro-Office is external.** It is the owner's separate fork. This repo only
   connects to it (URL + JWT secret); it never builds or vendors it.

---

## Component inventory and licenses

| Component | Role | License | Self-host notes |
|---|---|---|---|
| [kiwix-serve](https://github.com/kiwix/kiwix-tools) (kiwix-tools) | Serves ZIM files, full-text search | GPL-3.0 | Official image `ghcr.io/kiwix/kiwix-serve` |
| [SearXNG](https://github.com/searxng/searxng) | Private metasearch | AGPL-3.0 | Must enable `json` output format for tool use |
| [Vane](https://github.com/ItzCrazyKns/Vane) (formerly Perplexica) | AI answer engine over SearXNG | MIT | Can point at our Ollama + SearXNG |
| [Open WebUI](https://github.com/open-webui/open-webui) | Chat UI, tools, RAG | Open WebUI License (BSD-3 + branding clause) | Self-hosting allowed; **branding may not be removed** above 50 users/30 days without an enterprise license. See Phase 4 questions. |
| [Ollama](https://github.com/ollama/ollama) | Local LLM runtime | MIT | Model weights have **their own** licenses (see Phase 1 questions) |
| Euro-Office Document Server | Edit .docx/.md output | Owner's fork (ONLYOFFICE-derived, AGPL-3.0 assumed) | External; connect only |
| [Kolibri](https://github.com/learningequality/kolibri) (Phase 3) | Offline K-12 learning platform | MIT | Content channels carry individual licenses |
| OpenStax (Phase 3) | Textbooks | CC BY 4.0 (a few titles CC BY-NC-SA) | Record license per title |
| LibreTexts (Phase 3) | Textbooks | Mostly CC BY-NC-SA, varies per page | Kiwix already packages several LibreTexts ZIMs |
| Wikipedia / Wikimedia ZIMs | Encyclopedia content | CC BY-SA 4.0 (+ GFDL for text) | Attribution shown in article view |

Phase 4 candidates (not yet chosen) are listed in that phase.

---

## Phase 1 — Stack running with a small test ZIM

**Goal:** `docker compose up -d` on the homelab brings up every service, all
talking to each other, using a tiny ZIM so the loop is fast.

### Deliverables
- `compose.yaml` with services: `kiwix`, `searxng`, `vane`, `open-webui`,
  `ollama`, plus a Euro-Office connection defined by env vars only.
- `.env.example` documenting every variable (ports, secrets, paths, Euro-Office
  URL + JWT secret). Real `.env` is git-ignored.
- `config/searxng/settings.yml` with JSON output enabled, a generated secret,
  limiter configured for internal use.
- `scripts/fetch-test-zim.sh` — downloads one small ZIM (candidates:
  `wikipedia_en_100_mini` ≈ few MB, or `wikipedia_en_ray_charles` the classic
  Kiwix test file) into `data/zim/` and verifies its checksum.
- `scripts/pull-models.sh` — pulls one small chat model and (optionally) one
  embedding model into Ollama.
- `scripts/healthcheck.sh` — curls each service and reports up/down.
- Directory layout (all git-ignored):
  ```
  data/zim/        ZIM files (mounted read-only into kiwix)
  data/ollama/     model store
  data/open-webui/ Open WebUI state
  data/searxng/    SearXNG cache
  data/vane/       Vane state
  shared/exports/  chat exports readable by Euro-Office (Phase 2)
  ```

### Acceptance criteria
- kiwix-serve library page lists the test ZIM; `/search?pattern=...` returns
  results.
- SearXNG returns JSON at `/search?q=test&format=json`.
- Open WebUI can chat with an Ollama model.
- Vane answers a question using SearXNG + Ollama.
- Euro-Office Document Server `/healthcheck` is reachable from the stack's
  network.
- All image tags pinned (no `:latest`); `docker compose config` validates.

### Open questions — Phase 1
1. **Hardware:** CPU/RAM/disk on the homelab host? Is there a GPU (NVIDIA /
   AMD / Intel)? This decides the Ollama image variant and model sizes.
2. **Storage:** Where do large volumes live (local SSD, ZFS pool, NAS over
   NFS/SMB)? Full English Wikipedia with pictures is ~100+ GB.
3. **Networking:** Expose services on host ports, or behind an existing reverse
   proxy (Traefik / Caddy / Nginx Proxy Manager)? Internal DNS names?
   HTTPS certs?
4. **Access:** LAN-only, or also via VPN (WireGuard / Tailscale / Headscale)?
   Anything internet-facing?
5. **Auth:** Single user, or accounts for household/students? SSO (Authelia /
   Authentik) now or later?
6. **Euro-Office location:** Same Docker host (shared network) or separate
   machine? Its URL and JWT secret?
7. **Starter models:** Which chat model(s)? Model licenses differ: e.g. Qwen and
   Mistral releases are mostly Apache-2.0; Llama and Gemma ship under custom
   community licenses that permit self-hosting but are not OSI-approved.
   Is Apache/MIT-only a hard rule for models too?
8. **Test ZIM:** `wikipedia_en_100_mini` or something else?
9. **Updates:** Manual image bumps, or Renovate/Watchtower-style automation?
10. **Backups:** Which volumes need backup (Open WebUI DB, exports) vs. which
    are re-downloadable (ZIMs, models)?

---

## Phase 2 — Research tools in Open WebUI

**Goal:** The AI can look things up in the offline encyclopedia and the web,
cite what it found, and hand results to Euro-Office as documents.

### Deliverables (Open WebUI Tools, Python, stored in `tools/`)
1. **`kiwix_search`** — calls kiwix-serve's full-text search
   (`/search?books.name=<book>&pattern=<q>&format=xml`, exact endpoint to be
   confirmed against the pinned kiwix-serve version) and returns titles,
   snippets and article URLs. Supports searching one book or all books.
2. **`kiwix_fetch_article`** — fetches an article's HTML, strips it to clean
   text/Markdown (headings kept, infobox summarized, navboxes/references
   dropped), truncates to a token budget, returns with source URL + license
   line for citation.
3. **`web_search`** — SearXNG JSON API. (Alternative: Open WebUI's built-in
   SearXNG web-search integration; decide below.)
4. **`save_document`** — writes the current answer or a whole chat to
   `shared/exports/` as `.md` and/or `.docx` (via `python-docx` or pandoc), with
   a sources/attribution section.
5. **Euro-Office link** — produces a link that opens the saved file in
   Euro-Office (mechanism is an open question below).
6. A **"Researcher" model preset/system prompt** in Open WebUI that prefers
   kiwix first, web second, and always cites.
7. Tests for each tool against the Phase 1 test ZIM and a mocked SearXNG.

### Explicitly out of scope
- Bulk-embedding Wikipedia or any full ZIM into a vector store. (Open WebUI's
  RAG may still be used for user-uploaded documents.)

### Open questions — Phase 2
1. **Web search path:** Custom `web_search` tool, Open WebUI's native SearXNG
   integration, or both? Where does Vane fit — a separate "deep research"
   UI, or called from Open WebUI?
2. **Offline vs. online default:** Should web search be off by default and
   toggled per chat, to keep the "offline encyclopedia" feel?
3. **Opening files in Euro-Office:** Document Server is an editor engine, not a
   file browser; something must hand it a document URL + callback URL. Options:
   (a) a tiny custom connector service in this repo serving `shared/exports/`
   and implementing the Docs API callback, (b) an existing host such as
   Nextcloud or Seafile that Euro-Office already integrates with, (c) WOPI if
   the fork supports it. Which does your fork already support?
4. **Export format:** `.md`, `.docx`, or both? Include a template (letterhead,
   styles) for `.docx`? Should Euro-Office edits be saved back to the same
   folder?
5. **Citation style:** Inline links, footnotes, or a formal style (APA/MLA)
   for school use?
6. **Multi-book search:** Which ZIMs does the tool search by default once
   there are many (all, per content tier, per user selection)?
7. **Context budget:** Max article length passed to the model — depends on
   the chosen models' context windows.
8. **Filesystem permissions:** UID/GID for `shared/exports/` so Open WebUI
   writes and Euro-Office reads without running as root.

---

## Phase 3 — Content tiers and download scripts

**Goal:** Reproducible, resumable, checksum-verified downloads of curated
content bundles, selectable by tier.

### Proposed tiers (sizes approximate, to be confirmed at download time)

| Tier | Intended user | Example content |
|---|---|---|
| **K-12** | Children / secondary school | Wikipedia for Schools, Simple English Wikipedia, Wiktionary (mini), Kolibri channels (e.g. Khan Academy, PhET simulations), OpenStax high-school/AP titles |
| **Undergraduate** | University-level study | K-12 tier + English Wikipedia (no-pictures or mini), Wikibooks, Wikisource, Wikiversity, LibreTexts ZIMs, full OpenStax catalog, selected Stack Exchange ZIMs, Project Gutenberg |
| **Full** | Everything | Undergraduate tier + English Wikipedia maxi (with images), Wiktionary full, Wikivoyage, additional languages, larger Stack Exchange / TED / video ZIMs |

### Deliverables
- `content/manifests/<tier>.yaml` (tracked; the downloaded content is not):
  each entry lists source, URL pattern, expected size, license, and
  checksum/meta4 location.
- `scripts/content/kiwix-fetch.py` — resolves the **latest** dated ZIM from the
  Kiwix catalog (OPDS), downloads with resume (aria2c or curl), verifies
  checksum, atomically swaps old → new, and regenerates `library.xml` for
  kiwix-serve.
- `scripts/content/kolibri-import.sh` — imports channels by ID into a Kolibri
  container (Kolibri added to compose in this phase).
- `scripts/content/openstax-fetch.py` and `libretexts-fetch.py` — pull
  licensed materials; prefer existing Kiwix ZIMs for LibreTexts where
  available so they are searchable by the Phase 2 tools with no new code.
- `scripts/content/disk-estimate.py` — prints total size for a tier before
  downloading.
- A `LICENSES-CONTENT.md` generated from the manifests.

### Open questions — Phase 3
1. **Languages:** English only, or also other languages (which)?
2. **Disk budget per tier:** How much space can the Full tier take?
3. **Images/video:** Include pictures (`maxi`) or text-only (`nopic`) for
   Wikipedia in the Undergraduate tier? Any video ZIMs at all?
4. **Update cadence:** Monthly/quarterly refresh of ZIMs? Keep one previous
   version for rollback?
5. **Kolibri integration:** Run Kolibri as its own UI only, or also make its
   content searchable from the AI tools / desktop shell?
6. **OpenStax/LibreTexts format:** Store as PDF, as HTML, or convert to ZIM
   (via `zimit` / `openzim` tooling) so everything is searchable through
   kiwix-serve?
7. **Non-commercial content:** LibreTexts and some Kolibri/OpenStax items are
   CC BY-NC-SA. Fine for personal/household use — include them, or keep a
   strictly-commercial-OK tier?
8. **Curation:** Which Stack Exchange sites / Kolibri channels are in scope?
9. **Tier switching:** One tier active at a time, or install tiers
   cumulatively?

---

## Phase 4 — "Aero" desktop shell

**Goal:** A Windows Vista / Office 2007–inspired front end that ties it all
together as one encyclopedia experience. Original artwork and code only.

### Feature list
- **Article view** — renders kiwix articles with our own chrome: title bar,
  breadcrumb, table of contents pane, related articles, font sizing, print.
- **Ask sidebar** — chat panel that talks to the Phase 2 tools (via Open
  WebUI's API or directly to Ollama + our tool code), grounded on the open
  article.
- **Research Organizer** — collect articles, quotes and chat snippets into
  projects; export a project to `.docx` → Euro-Office.
- **Quiz mode** — generates questions from an article or a Kolibri/OpenStax
  unit; tracks scores locally.
- **Atlas** — offline world map with place search linking to articles.
- **Timeline** — interactive timeline of events linked to articles.
- Ribbon-style toolbar, glass title bars, Aero-style transitions.

### Candidate tech (to decide)
- **Delivery:** web app served from the stack (works on any device) vs.
  a desktop wrapper (Tauri — MIT/Apache-2.0) vs. both.
- **UI:** plain TypeScript + a component library, or a framework
  (Svelte/Vue/React — all MIT).
- **Aero styling:** hand-written CSS inspired by the era; existing MIT
  projects like 7.css can be references. **No Microsoft assets** (icons,
  wallpapers, sounds, fonts). Font candidates: Selawik (OFL, metric-compatible
  with Segoe UI), Noto Sans, Open Sans.
- **Atlas:** MapLibre GL JS (BSD-3) + OpenStreetMap data in a Protomaps
  PMTiles file (ODbL data, BSD tooling); geotagged Wikipedia coordinates for
  pins.
- **Timeline:** vis-timeline (Apache-2.0/MIT) fed by Wikidata dates
  (CC0) extracted offline.

### Open questions — Phase 4
1. **Name/branding:** "Magnus Carta" as the product name? "Encarta" and
   Windows/Office visual assets are Microsoft trademarks/copyright — we evoke
   the style, but must not reuse the name or assets. Agreed?
2. **Delivery target:** Browser app, desktop app (which OSes?), or kiosk-style
   full-screen mode?
3. **Relationship with Open WebUI:** Shell calls Open WebUI's API (keeps its
   users, tools, history; its branding clause only matters if we re-skin
   Open WebUI itself) vs. shell talks to Ollama + our own tool service directly
   (Open WebUI becomes optional). Which?
4. **Users and profiles:** Per-child profiles, parental controls, age-based
   content filtering tied to tiers?
5. **Atlas scope and size:** World at low zoom only (~1 GB) or detailed
   regional tiles (tens of GB)?
6. **Timeline data:** Build from Wikidata dump (large, one-time processing) or
   a hand-curated smaller dataset?
7. **Quiz persistence:** Local-only per device, or stored server-side per user?
8. **Multimedia:** Any "MindMaze"-style game, audio pronunciations, or
   video — and from which openly licensed sources?
9. **Accessibility:** Keyboard navigation, screen-reader support, high-contrast
   theme alongside Aero?

---

## Cross-cutting open questions
1. **Repo license** for our own code: MIT, Apache-2.0, or AGPL-3.0 (matching
   SearXNG/kiwix spirit)?
2. **CI:** Add GitHub Actions for lint (`docker compose config`, shellcheck,
   ruff, pytest) starting Phase 1?
3. **Target Docker host OS** and Compose version (v2 plugin assumed).
4. **Telemetry:** Confirm all telemetry disabled in every service (Open WebUI,
   Vane, Ollama) — assumed yes.
