# encarta-stack

A self-hosted, Encarta-style offline encyclopedia and AI research workstation
for a Docker homelab.

> **Status: planning (Phase 0).** The compose stack is a draft and has not
> been deployed. See [PLAN.md](PLAN.md).

## Components
| | Component | Role |
|---|---|---|
| 📚 | [kiwix-serve](https://github.com/kiwix/kiwix-tools) | Offline Wikipedia and other ZIM libraries, full-text search |
| 🔎 | [SearXNG](https://github.com/searxng/searxng) | Private web search |
| 🧭 | [Vane](https://github.com/ItzCrazyKns/Vane) | AI answer engine over SearXNG |
| 💬 | [Open WebUI](https://github.com/open-webui/open-webui) + [Ollama](https://github.com/ollama/ollama) | Local AI chat with encyclopedia and web tools |
| 📝 | Euro-Office Document Server | Edit saved research (separate project, connected by URL) |
| 🪟 | Aero desktop shell (Tauri) | Later: article view, Ask sidebar, Research Organizer, quizzes, atlas, timeline |

## Docs
- [PLAN.md](PLAN.md) — phases, checkboxes, decisions needed
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — services, ports, diagram, integrations
- [docs/CONTENT.md](docs/CONTENT.md) — content sources, licenses, editions, sizes
- [docs/OPERATIONS.md](docs/OPERATIONS.md) — running and changing the stack
- [CLAUDE.md](CLAUDE.md) — rules for contributors and AI sessions

## Quick start (after Phase 1)
```sh
cd stack
cp .env.example .env   # edit secrets, paths, tags
docker compose up -d
```
Default ports (localhost): kiwix 8080 · SearXNG 8081 · Open WebUI 3000 · Vane 3001.

## Licensing
All services are open source and self-hostable; see
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Content and model weights are
never stored in this repository and keep their own licenses
([docs/CONTENT.md](docs/CONTENT.md)). Not affiliated with Microsoft, Kiwix or
the Wikimedia Foundation; "Encarta" is a Microsoft trademark, used here only
as a private project nickname.
