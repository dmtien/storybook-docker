# Headless Storybook (Docker Compose)

Builds a brand-new Storybook project from scratch on first run, then serves
it headlessly (`--ci`, bound to `0.0.0.0`) with no local Node.js install
required on your machine.

## Usage

```bash
docker compose up --build
```

First run will scaffold the project and run `npm install` inside the
container — this can take 1–3 minutes. You'll see it land in `./storybook-app`
on your host machine. Once you see `Storybook ... started`, open:

```
http://localhost:6006
```

Subsequent `docker compose up` runs detect the existing project and just
start the dev server (no re-scaffolding).

## Customizing the framework

Default is React + Vite. To scaffold a different stack, edit the
`environment:` block in `docker-compose.yml` before the first run:

| STORYBOOK_TYPE   | Notes                          |
|------------------|---------------------------------|
| `react` (default)| pair with `STORYBOOK_BUILDER=vite` or `webpack5` |
| `vue3`           |                                  |
| `angular`        |                                  |
| `svelte`         |                                  |
| `sveltekit`      |                                  |
| `web_components` |                                  |
| `html`           | framework-agnostic              |
| `preact`, `solid`, `qwik`, `nextjs`, `nuxt`, `ember` | also supported |

`STORYBOOK_BUILDER` accepts `vite`, `webpack5`, or `rsbuild`.

## Deploying with Portainer

This compose file uses `build: .`, so Portainer needs access to the
`Dockerfile` and `entrypoint.sh`, not just the YAML — that rules out the
"Web editor" / "Upload" stack methods on their own (those only send the
compose text, with no build context behind it).

**Option 1 — Git repository stack (recommended)**
1. Push `docker-compose.yml` (or `docker-compose.portainer.yml`, see below),
   `Dockerfile`, and `entrypoint.sh` to a Git repo.
2. In Portainer: **Stacks → Add stack → Repository**, fill in the repo URL,
   branch, and Compose path, then **Deploy the stack**. Portainer clones the
   repo and builds the image itself.

**Option 2 — Pre-build and push an image**
Build and push the image yourself once:
```bash
docker build -t yourname/headless-storybook:latest .
docker push yourname/headless-storybook:latest
```
Then deploy via **Stacks → Add stack → Web editor**, pasting a version of
the compose file with `image: yourname/headless-storybook:latest` in place
of `build: .`. No build context needed at deploy time.

**`docker-compose.portainer.yml`** is a variant of the main compose file
that swaps the host bind mount for a named volume (`storybook_app`), so it
doesn't depend on a known host filesystem path — handy when Portainer is
managing a remote/agent environment you don't have direct shell access to.
To get the project files back out of that volume later (e.g. to back them
up or move them to your own machine), use Portainer's volume browser, or:
```bash
docker cp <container_name>:/app ./storybook-app
```

## Notes

- You may see a non-blocking warning about Playwright browser binaries
  during the first-run scaffold (it's pulled in by Storybook's testing
  addon). It doesn't affect Storybook's ability to serve your stories —
  safe to ignore. If you want a leaner install without it, look at the
  `--features` flag in `npx storybook init --help` inside the container.
- To start completely fresh: `docker compose down -v && rm -rf storybook-app`.
- This setup is meant for development/preview use. If you eventually want
  a production-style static export instead of a live dev server, that's a
  different (simpler) setup — just ask.
