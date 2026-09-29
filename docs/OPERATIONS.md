# Operations

How to run and adjust encarta-stack. All commands run from `stack/` unless
noted. Nothing here has been run yet (Phase 0); fix any step that turns out
wrong when Phase 1 is executed.

## First start

```sh
cd stack
cp .env.example .env           # set secrets, paths, image tags
mkdir -p data/zim data/exports
docker compose config -q       # validate
docker compose up -d
docker compose ps
```

## Add a service

1. Confirm the license allows self-hosting; add it to the services table in
   `docs/ARCHITECTURE.md`.
2. Check image name, port, volumes and env vars against the project's
   **current** official docs.
3. Add the service to `docker-compose.yml`; tag via a `<NAME>_TAG` variable
   in `.env.example`; data under `${DATA_DIR}/<service>`.
4. Add a health check (below) and integration rows in `ARCHITECTURE.md`.
5. `docker compose config -q && docker compose up -d <service>`.
6. One service per commit; docs in the same commit.

## Remove a service

1. `docker compose stop <service> && docker compose rm <service>`.
2. Remove it from `docker-compose.yml`, `.env.example` and every table in
   `ARCHITECTURE.md`; remove integrations that pointed at it.
3. Delete `${DATA_DIR}/<service>` only after a backup, if it held user data.

## Swap a service (e.g. a different search or chat UI)

1. Add the replacement as a new service on a different host port.
2. Re-point integrations (env vars in the other services, tool valves).
3. Test, then remove the old service as above. Log the swap in the
   decisions log in `CLAUDE.md`.

## Update a service

```sh
# 1. Read the upstream release notes for breaking changes.
# 2. Change <NAME>_TAG in .env (and the candidate in .env.example).
docker compose pull <service>
docker compose up -d <service>
docker compose logs -f <service>
# 3. Run health checks. If broken: set the old tag back and `up -d` again.
# 4. Record tag + digest in ARCHITECTURE.md "Pinned versions":
docker image inspect --format '{{index .RepoDigests 0}}' <image>:<tag>
```

Back up `data/open-webui` before updating Open WebUI (database migrations).

## Add content

1. Find the file at <https://download.kiwix.org/zim/> (see `docs/CONTENT.md`).
2. Download into `ZIM_DIR` with resume, then verify the checksum
   (Kiwix publishes `.sha256` / `.meta4` next to each file):
   ```sh
   cd "$ZIM_DIR"
   curl -LO -C - https://download.kiwix.org/zim/wikipedia/<file>.zim
   curl -LO https://download.kiwix.org/zim/wikipedia/<file>.zim.sha256
   sha256sum -c <file>.zim.sha256
   ```
3. `docker compose restart kiwix` (it serves `*.zim` at start-up).
4. Remove the superseded dated ZIM once the new one works.

Phase 3 replaces these steps with scripts and edition manifests.

## Manage Ollama models

```sh
docker compose exec ollama ollama list
docker compose exec ollama ollama pull <model:tag>
docker compose exec ollama ollama rm <model:tag>
docker compose exec ollama ollama ps          # loaded models / memory
```
Check each model's license before pulling; record chosen models in the
decisions log.

## Health checks

| Service | Check (from the host) | Healthy when |
|---|---|---|
| kiwix | `curl -fsS http://127.0.0.1:8080/catalog/v2/root.xml` | HTTP 200 |
| kiwix search | `curl -fsS 'http://127.0.0.1:8080/search?books.name=<zim>&pattern=test&format=xml'` | XML with results |
| searxng | `curl -fsS 'http://127.0.0.1:8081/search?q=test&format=json'` | JSON with `results` |
| open-webui | `curl -fsS http://127.0.0.1:3000/health` | `{"status":true}` |
| ollama | `docker compose exec ollama ollama list` | lists models |
| vane | `curl -fsS -o /dev/null http://127.0.0.1:3001/` | HTTP 200 |
| Euro-Office | `curl -fsS "$EUROOFFICE_URL/healthcheck"` | `true` *(verify for the fork)* |

Phase 1 turns this into `scripts/healthcheck.sh` and compose `healthcheck:`
blocks where the image has curl/wget.

## Backups

| Path | Contents | Back up? |
|---|---|---|
| `data/open-webui` | Users, chats, tools, presets | **Yes** (stop service or copy SQLite safely) |
| `data/exports` | Saved documents | **Yes** |
| `data/vane` | Vane config and history | Yes |
| `stack/.env` | Secrets | Yes, to a secure location — never git |
| `data/searxng` | Cache | No |
| `data/ollama` | Models | No — re-pull |
| `ZIM_DIR` | ZIM files | No — re-download (or keep one offline copy if bandwidth is scarce) |

```sh
docker compose stop open-webui vane
tar czf backup-$(date +%F).tgz data/open-webui data/exports data/vane
docker compose start open-webui vane
```
