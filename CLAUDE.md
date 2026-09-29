# CLAUDE.md

Guidance for Claude (and other contributors) working in this repository.

## What this project is
Magnus Carta is an offline, self-hosted encyclopedia + AI research stack for a
Docker homelab: kiwix-serve (ZIM encyclopedias), SearXNG + Vane (web and AI
search), Open WebUI + Ollama (chat), connected to an external Euro-Office
Document Server. A Vista/Office 2007 "Aero"-style desktop shell comes last
(Phase 4). See `PLAN.md` for phases and open questions.

## Current phase
**Phase 0 — planning only.** Do not add compose files, scripts or code until
the owner has reviewed `PLAN.md` and answered the Phase 1 open questions.
Work one phase at a time; stop for review at the end of each phase.

## Hard rules
- **Never commit content or state:** no `.zim`, model weights (`.gguf`,
  `.safetensors`, …), Docker volumes, exports, databases or `.env`. They are
  covered by `.gitignore`; keep it that way. Commit scripts and manifests that
  *fetch* content instead.
- **Open source only.** Every new dependency must have a license that permits
  self-hosting. Record it in the license table in `PLAN.md` when adding it.
  Flag non-OSI licenses (e.g. Open WebUI's branding clause, Llama/Gemma model
  licenses) to the owner rather than silently adopting them.
- **Do not embed whole ZIMs into a vector DB.** Encyclopedia retrieval goes
  through kiwix-serve's full-text search + article fetch at query time.
- **Euro-Office is external.** It is the owner's separate fork. Only connect
  to it via configuration (URL, JWT secret). Never vendor, build or modify it
  from this repo.
- **No Microsoft assets or trademarks** in the Phase 4 shell: evoke the Aero
  style with original CSS/artwork and openly licensed fonts/icons. Do not call
  the product "Encarta".
- **Pin versions.** Docker images use explicit tags (no `:latest`); Python/JS
  deps are pinned.
- **No secrets in git.** Use `.env` (ignored) and keep `.env.example` current.

## Conventions (apply from Phase 1)
- Compose file: `compose.yaml` at repo root; one service per component;
  services talk over an internal Docker network by service name.
- Bind-mounted data under `data/<service>/`; shared exports under
  `shared/exports/`.
- Service config under `config/<service>/`.
- Scripts under `scripts/` (POSIX `sh`/bash, `set -euo pipefail`, shellcheck
  clean) or Python 3.11+ (ruff-clean, type hints).
- Open WebUI tools under `tools/`, one file per tool, each with tests.
- Downloads must be resumable and checksum-verified.
- Before committing: `docker compose config -q` (once compose exists),
  `shellcheck scripts/**/*.sh`, `ruff check`, `pytest`.

## Useful references
- kiwix-serve: https://wiki.kiwix.org/wiki/Kiwix-serve
- Kiwix ZIM downloads: https://download.kiwix.org/zim/
- SearXNG docs: https://docs.searxng.org/
- Vane: https://github.com/ItzCrazyKns/Vane
- Open WebUI tools: https://docs.openwebui.com/features/plugin/tools/
- Ollama: https://github.com/ollama/ollama
