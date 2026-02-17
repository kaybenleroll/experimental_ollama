# Agents

This project uses two cooperating containers:

- **ollama**: Runs the Ollama server and serves the API on port 11434. Models are stored under `data/ollama/` (bind-mounted).
- **dev**: Interactive workspace for coding, tooling, and calling Ollama over the internal network. Mounts the repo at `/workspace` and reaches Ollama at `http://ollama:11434`.

## Lifecycle

- Start both: `COMPOSE_CMD="podman compose" just up` (or `just up` with docker)
- Stop/remove: `COMPOSE_CMD="podman compose" just down`
- Shell into dev: `COMPOSE_CMD="podman compose" just shell`
- Tail logs: `COMPOSE_CMD="podman compose" just logs ollama`

## Common operations

- Pull a model into the Ollama agent: `just pull-model <model>` (e.g., `llama3`).
- Call the API from dev (examples):
  - `curl http://ollama:11434/api/tags`
  - `curl http://ollama:11434/api/generate -d '{"model":"llama3","prompt":"Hello"}'`

## Configuration notes

- Environment passthrough: `DEV_USER`, `DEV_UID`, `DEV_GID` control the dev container user; `OLLAMA_HOST` defaults to `http://ollama:11434` inside dev.
- Persistence: Model files live in the named volume `ollama_data` so container rebuilds keep downloaded weights.
- Networking: The dev container resolves the Ollama agent by the compose service name `ollama`.

## GPU enablement (optional)

If you have GPUs, add the appropriate runtime flags to the `ollama` service in `docker-compose.yml` (e.g., for NVIDIA: `deploy.resources.reservations.devices` or `runtime: nvidia` plus `NVIDIA_VISIBLE_DEVICES=all`).
