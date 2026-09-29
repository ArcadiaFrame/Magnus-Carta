# CLAUDE.md — encarta-stack

Base instructions for every session in this repo. Read this first; read other
files only as needed.

## Project summary
encarta-stack is a self-hosted, Encarta-style offline encyclopedia and AI
research workstation for a Docker homelab:
- **kiwix-serve** — offline Wikipedia and other ZIM files, full-text search
- **SearXNG** — private metasearch (JSON output enabled)
- **Vane** (formerly Perplexica) — AI search, slim image pointed at our SearXNG
- **Open WebUI + Ollama** — local AI chat, with our tools
- **Euro-Office Document Server** — *separate project*; we only connect to it
- Later: a Windows Vista / Office 2007 "Aero" desktop shell built with Tauri

## Repo map
```
CLAUDE.md                 this file: rules, current state, decisions log
PLAN.md                   phases with checkboxes and "Decide:" items
README.md                 short overview
docs/ARCHITECTURE.md      services, diagram, integrations, pinned versions, tools
docs/CONTENT.md           sources, licenses, editions, disk sizes
docs/OPERATIONS.md        add/remove/swap/update services, content, models, health, backups
stack/docker-compose.yml  the stack
stack/.env.example        every variable (copy to stack/.env, git-ignored)
stack/searxng/settings.yml
tools/                    Open WebUI tools (Phase 2)
presets/                  Open WebUI model presets (Phase 2)
content/manifests/        edition manifests (Phase 3)
scripts/                  fetch / update / health scripts
shell/                    Tauri Aero shell (Phase 4)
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
8. **Euro-Office is external.** Connect via `EUROOFFICE_URL` /
   `EUROOFFICE_JWT_SECRET` only; never vendor, build or modify it here.
9. **Stop for review** at the end of each phase and whenever a "Decide:" item
   blocks progress.
10. **Save tokens:** `grep`/`rg` for what you need instead of reading large
    files or logs whole; read files in ranges; never open ZIMs or model files.

## End-of-session checklist
- [ ] `docker compose -f stack/docker-compose.yml config -q` passes (with a `.env`)
- [ ] Scripts: `shellcheck`; Python: `ruff check` and `pytest` (once they exist)
- [ ] `git status` shows no data, models, ZIMs or secrets staged
- [ ] PLAN.md boxes ticked; ARCHITECTURE/CONTENT/OPERATIONS updated
- [ ] "Current state" below updated; decisions log appended
- [ ] Committed and pushed

## Current state
*Updated 2026-09-29.*
- Phase 0 complete: planning docs and a draft, **undeployed** compose stack.
- Image names, ports, env vars and kiwix/SearXNG APIs checked against upstream
  repos on 2026-09-29. Image tags in `.env.example` are unverified candidates.
- Nothing has been run. Next: owner answers Phase 1 "Decide:" items in PLAN.md.

## Decisions log
| Date | Decision | Why |
|---|---|---|
| 2026-09-29 | Retrieval through kiwix-serve search/article tools; no vector index of ZIMs | Full Wikipedia embeddings are huge and stale; kiwix already has a full-text index |
| 2026-09-29 | Euro-Office stays external, connected by URL + JWT | It is a separate project (owner's fork) |
| 2026-09-29 | Compose lives in `stack/`; runtime data in `stack/data/` (configurable) | Keeps repo root for docs/code |
| 2026-09-29 | Host ports bind to `127.0.0.1` by default | Safe default until reverse proxy / LAN exposure is decided |
| 2026-09-29 | SearXNG limiter off, no Valkey | Internal-only instance queried by our own services; revisit if exposed |
| 2026-09-29 | Vane uses the slim image with our SearXNG | One SearXNG for the whole stack |
