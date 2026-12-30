# Vision

*encarta-stack is the internal codename; the product name is still to be chosen.*

A home reference library that works with the internet unplugged and gets
better when it's connected. Three ideas, one system:

| Idea | What we take from it | What we leave out |
|---|---|---|
| **Encarta** | One trustworthy, browsable place for general knowledge: articles, a dictionary, an atlas, a timeline, quizzes; a polished desktop app | Microsoft names and assets |
| **Library of Alexandria** | Keep a durable copy of core human knowledge, with a catalog: where each item came from, its version, checksum and license; backed up to the NAS | Hoarding for its own sake; anything not openly licensed or public domain |
| **Project NOMAD** | Offline-first and adaptive: modular content packs in tiers (Essential / Standard / Comprehensive); back-to-basics, DIY and skills know-how (repair, building, growing food, basic health); offline maps; easy updates; sized to the hardware | Its container manager (we keep one compose file), its `:latest` images, its name, and its video collections (no bulk video) |

Plus a **Learn** layer that turns the library into teaching:

- **Topic wikis (STORM):** ask for a topic, and an AI researches it in the
  offline encyclopedia (and the web, when online) and writes a cited,
  Wikipedia-style article into your own wiki. Co-STORM lets you steer the
  research as it happens.
- **Courses (owner's course builder):** an MCP- and API-driven app that reads
  textbooks with Docling, builds courses in Canvas LMS, and attaches
  supplementary readings, found through our library MCP server (library
  first, web when online).

## Principles

1. **Offline first, online better.** Every feature has an offline path. When
   the internet is up, features add fresh web results, downloads and updates.
   Answers say which sources they used, offline or web.
2. **Core first.** General encyclopedic knowledge and grounded AI come before
   anything else. A module earns its place by doing something nothing else in
   the stack does.
3. **No BS.** One tool per job (one chat UI, one search engine, one map
   viewer). Text and pictures, not bulk video. No telemetry, no filler
   dashboards, no unpinned images, no AI answers without citations.
4. **Grounded AI.** The AI reads the library through search tools at question
   time and cites what it read. It never relies on a vector index of the whole
   encyclopedia.
5. **Adaptive.** Content comes in packs and tiers; services come as optional
   modules. The same repo serves a small box or the full homelab, and a disk
   estimate is shown before anything downloads.
6. **Legal and durable.** Only openly licensed or public-domain content. Every
   item is in the catalog and can be re-downloaded and checksum-verified.

## Modules

| Module | Purpose | Built on | Status |
|---|---|---|---|
| **Reference** | Encyclopedia, dictionary, practical references | kiwix-serve | Phase 1 (configured) |
| **Search** | Private web search for people and AI | SearXNG | Phase 1 (configured) |
| **Ask** | Chat with citations from the library, then the web | Open WebUI + our library MCP server; Ollama on DS9 | Phase 1 runs it, Phase 2 grounds it |
| **Library** | Content packs, catalog, updates, NAS mirror | Scripts + manifests; kiwix-serve | Phase 3 |
| **Learn** | Topic wikis and courses | STORM / Co-STORM; owner's course builder | Phase 4 |
| **Atlas** | Offline maps with place search to articles | Protomaps PMTiles + MapLibre | Phase 5 |
| **Documents** | Save and edit research | Nextcloud + Euro-Office (external) | Phase 2 |
| **Desktop app** | The Aero front end that ties it together | Tauri | Phase 6 |

Vane (AI web search) is in the Phase 1 stack. It can be brilliant or
frustrating, and it overlaps with Ask's web search, so Phase 2 settles it with
a side-by-side test on real questions. It is not a STORM source.

## What "done" looks like

- WAN unplugged: look up an article, ask a question and get a cited answer,
  read a book, open a map, generate a topic wiki from offline sources.
- WAN connected: the same, plus fresh web sources, and the library updates
  itself when you run the update.
- A new topic of interest becomes a cited wiki article, then a course with
  readings, saved where the desktop app and Nextcloud can open it.
