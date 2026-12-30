# Operations

How to run and adjust encarta-stack (internal codename). Commands run from
`stack/` on the service host unless noted. Steps marked *(untested)* have not
been run on the service host yet; fix them when they are.

## First start

```sh
cd stack
cp .env.example .env     # BIND_ADDR = service host LAN IP, OLLAMA_BASE_URL = DS9,
                         # SEARXNG_SECRET / WEBUI_SECRET_KEY = openssl rand -hex 32
../scripts/fetch-dev-set.sh              # Dev set ZIMs into ZIM_DIR (sha256-verified)
docker compose config -q                 # validate
docker compose up -d searxng kiwix       # then open-webui, then vane
docker compose up -d open-webui vane
docker compose ps                        # all "healthy"
../scripts/healthcheck.sh                # end-to-end, incl. DS9 and Euro-Office
```

Then:
1. Open WebUI: create the admin account (first sign-up becomes admin).
2. Vane: complete first-run setup; choose Ollama and `qwen3.5:9b`.
3. Nginx Proxy Manager: add a proxy host per service (below).

Note: the SearXNG container chowns `stack/searxng/` to its own uid (977). If
that makes `git pull` complain, `sudo chown -R $USER stack/searxng` before
pulling, or copy `settings.yml` to a directory under `DATA_DIR` and point the
volume there.

## Network access

- Every published port binds to `BIND_ADDR` (the service host's LAN IP only).
- **Nginx Proxy Manager** (on another host) gives each service an internal
  hostname, proxying to `http://BIND_ADDR:<port>`: kiwix 8080, SearXNG 8081,
  Open WebUI 3000 (enable *Websockets Support*), Vane 3001. Keep
  `SEARXNG_BASE_URL` and `OPEN_WEBUI_PUBLIC_URL` in `.env` equal to those
  hostnames.
- **No public exposure.** Do not add these hosts to the Cloudflare Tunnel
  until Cloudflare Access policies protect them (PLAN.md Phase 1 follow-up).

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

1. Dev set: `scripts/fetch-dev-set.sh`. Other books: `scripts/fetch-dev-set.sh <book_name>` works for any book under `/zim/wikipedia/` (`--base` for other folders). Manually: find the file at <https://download.kiwix.org/zim/> (see `docs/CONTENT.md`).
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

Phase 3 replaces these steps with `scripts/content/fetch.py` and pack manifests (see docs/CONTENT.md).

## Manage Ollama models (on DS9)

Ollama is not part of this stack; it runs on DS9. Run these **on DS9**
(prefix with `docker exec <ollama-container>` if Ollama runs in Docker there):

```sh
ollama list
ollama pull <model:tag>
ollama rm <model:tag>
ollama ps                  # loaded models / VRAM use (T1000 has 4 GB)
```
From the service host, the model list is at `curl $OLLAMA_BASE_URL/api/tags`.
DS9's Ollama must listen on the LAN (`OLLAMA_HOST=0.0.0.0:11434`).
Check each model's license before pulling (Apache/MIT preferred; custom
licenses OK for personal use); record chosen models in the decisions log.

## Health checks

- **Containers:** each service has a compose `healthcheck` (Open WebUI's is
  built into its image). `docker compose ps` shows `healthy`.
- **End to end:** `scripts/healthcheck.sh [--env FILE]` checks, from the
  service host, every endpoint below and exits with the number of failures.

| Check | Request | Healthy when |
|---|---|---|
| kiwix | `GET http://BIND_ADDR:8080/catalog/v2/entries?count=1` | 200 |
| kiwix search | `GET /search?books.name=<ZIM name>&pattern=the&format=xml&pageLength=1` | RSS with an `<item>` |
| searxng | `GET http://BIND_ADDR:8081/search?q=test&format=json` | JSON with `results` |
| open-webui | `GET http://BIND_ADDR:3000/health` | `{"status":true}` |
| vane | `GET http://BIND_ADDR:3001/` | 200 |
| ollama (DS9) | `GET $OLLAMA_BASE_URL/api/tags` | 200 and lists `OLLAMA_EXPECTED_MODEL` |
| euro-office | `GET $EUROOFFICE_URL/healthcheck` | `true` (skipped if unset) |

## Backups (to Empok Nor)

| Path (service host) | Contents | Back up? |
|---|---|---|
| `DATA_DIR/open-webui` | Users, chats, tools, presets | **Yes** (stop the service first, or copy the SQLite DB safely) |
| `DATA_DIR/vane` | Vane config and history | Yes |
| `stack/.env` | Secrets | Yes — to a restricted share only, never git |
| `DATA_DIR/searxng` | Cache | No |
| `ZIM_DIR` | ZIM files | No — re-download with the scripts |
| Ollama models | On DS9 | No — re-pull |
| Saved documents | In Nextcloud (Phase 2) | Covered by Nextcloud's own backups |

*(untested)* Example, assuming Empok Nor is mounted at `/mnt/empoknor`:

```sh
docker compose stop open-webui vane
tar czf /mnt/empoknor/encarta-stack/backup-$(date +%F).tgz \
    data/open-webui data/vane .env
docker compose start open-webui vane
```
Decide the mount/transport (NFS, SMB, rsync over SSH) and schedule when
setting this up on the service host.
