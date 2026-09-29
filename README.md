# Magnus Carta

An offline encyclopedia and AI research workstation for your homelab, in the
spirit of the classic CD-ROM multimedia encyclopedias.

> **Status: Phase 0 (planning).** Nothing runs yet. See [PLAN.md](PLAN.md).

## What it will be
- **Offline encyclopedia** — Wikipedia and other ZIM libraries served by
  [kiwix-serve](https://github.com/kiwix/kiwix-tools).
- **Private web search** — [SearXNG](https://github.com/searxng/searxng), with
  AI answers from [Vane](https://github.com/ItzCrazyKns/Vane).
- **AI chat** — [Open WebUI](https://github.com/open-webui/open-webui) +
  [Ollama](https://github.com/ollama/ollama), with tools that search and read
  the offline encyclopedia (no giant vector database) and the web.
- **Documents** — save research as `.md`/`.docx` into a shared folder and open
  it in a Euro-Office Document Server (external, connected by URL).
- **Curated content tiers** — K-12, undergraduate, and full bundles built from
  Kiwix ZIMs, Kolibri, OpenStax and LibreTexts.
- **Later:** a Windows Vista / Office 2007–inspired "Aero" desktop shell with
  article view, Ask sidebar, Research Organizer, quizzes, atlas and timeline.

## Roadmap
| Phase | Scope |
|---|---|
| 0 | Planning docs (this commit) |
| 1 | Docker Compose stack running with a small test ZIM |
| 2 | Open WebUI research tools (kiwix search/fetch, SearXNG, export to Euro-Office) |
| 3 | Content tiers + download scripts |
| 4 | Aero desktop shell |

Details and open decisions: [PLAN.md](PLAN.md).

## Requirements (expected)
- Linux host with Docker Engine and Compose v2
- Disk: a few GB for testing; 100+ GB for full English Wikipedia with images
- Optional GPU for faster local models

## Repository layout (planned)
```
compose.yaml        service definitions (Phase 1)
config/             per-service configuration
scripts/            setup, fetch and health-check scripts
tools/              Open WebUI tools (Phase 2)
content/manifests/  content tier manifests (Phase 3)
data/, shared/      runtime data — git-ignored
```

## Licensing
All components are open source and self-hostable; see the license table in
[PLAN.md](PLAN.md). Content (ZIMs, textbooks) and model weights are never stored
in this repository and keep their own licenses. This project is not affiliated
with Microsoft, Kiwix, or the Wikimedia Foundation.
