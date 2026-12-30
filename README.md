# encarta-stack

*Internal codename. The product name is still to be chosen.*

A self-hosted reference library and AI research workstation for a Docker
homelab: offline first, better online. It takes the browsable, trustworthy
feel of a CD-ROM encyclopedia, a Library-of-Alexandria-style cataloged
collection of openly licensed knowledge, and Project NOMAD's adaptive,
works-with-the-internet-down design, then adds AI that cites its sources and
builds topic wikis and courses. See [docs/VISION.md](docs/VISION.md).

> **Status: Phase 1 in progress.** Stack config and scripts are ready and
> sandbox-tested; not yet running on the homelab. See [PLAN.md](PLAN.md).

## Components
| | Component | Role |
|---|---|---|
| 📚 | [kiwix-serve](https://github.com/kiwix/kiwix-tools) | Offline Wikipedia and other ZIM libraries, full-text search |
| 🔎 | [SearXNG](https://github.com/searxng/searxng) | Private web search |
| 🧭 | [Vane](https://github.com/ItzCrazyKns/Vane) | AI answer engine over SearXNG |
| 💬 | [Open WebUI](https://github.com/open-webui/open-webui) | Local AI chat with encyclopedia and web tools |
| 🧠 | [Ollama](https://github.com/ollama/ollama) | LLM runtime — external, on a separate GPU host |
| 📝 | Euro-Office Document Server + Nextcloud | Edit saved research (external, connected by URL) |
| 📦 | Content packs + catalog | Later: Core, Learning, Practical, Technical, Books, Maps in Essential/Standard/Comprehensive tiers |
| 🎓 | [STORM](https://github.com/stanford-oval/storm) + course builder | Later: AI-written topic wikis with citations; courses from textbooks with readings |
| 🗺️ | Offline maps | Later: Protomaps + MapLibre |
| 🪟 | Aero desktop app (Tauri) | Later: article view, Ask sidebar, Learn, Research Organizer, quizzes, atlas, timeline |

## Docs
- [docs/VISION.md](docs/VISION.md) — what this is and why
- [PLAN.md](PLAN.md) — phases, checkboxes, decisions needed
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — services, ports, diagram, integrations
- [docs/CONTENT.md](docs/CONTENT.md) — content packs and tiers, licenses, sizes
- [docs/OPERATIONS.md](docs/OPERATIONS.md) — running and changing the stack
- [CLAUDE.md](CLAUDE.md) — rules for contributors and AI sessions

## Quick start
```sh
cd stack
cp .env.example .env          # LAN IP, Ollama URL, secrets
../scripts/fetch-dev-set.sh   # small test ZIMs
docker compose up -d
../scripts/healthcheck.sh
```
Default ports (on the LAN IP): kiwix 8080 · SearXNG 8081 · Open WebUI 3000 · Vane 3001.
Details: [docs/OPERATIONS.md](docs/OPERATIONS.md).

## Licensing
All services are open source and self-hostable; see
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Content and model weights are
never stored in this repository and keep their own licenses
([docs/CONTENT.md](docs/CONTENT.md)). Not affiliated with Microsoft, Kiwix or
the Wikimedia Foundation. Nothing user-facing uses Microsoft names or assets.
