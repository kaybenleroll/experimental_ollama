# experimental_ollama

A containerized Ollama environment for experimenting with different LLMs, using **podman** and dynamic instance management.

## Overview

The setup consists of:

- **Main `ollama` service** (compose.yml): Always-on Ollama server on port 11434
- **`dev` container**: Interactive workspace for testing and API calls
- **Dynamic experimental instances**: Spin up additional Ollama servers on demand with different models using just recipes

## Quick Start

### Build and Start Main Services

```bash
just up
```

This starts:
- `ollama` on port 11434
- `dev` container with access to the workspace and network

### Open a Dev Shell

```bash
just shell
```

Inside the shell, reach Ollama at `http://ollama:11434`.

### Pull and Run Models

Pull a model into the main instance:

```bash
just pull-model mistral
just run-model mistral "What is machine learning?"
```

List available models:

```bash
just list-models
```

## Dynamic Experimental Instances

Create temporary Ollama instances with different models on different ports. All instances share the same `ollama_data` volume for efficient model storage — pull once, run anywhere.

### Create Instances

The instance name is derived from the model being tested:

```bash
# Create instance for Mistral (7B) on port 11435
just exp-create mistral 11435

# Create instance for CodeLlama (7B) on port 11436
just exp-create codellama 11436

# Create instance for Qwen (14B) on port 11437
just exp-create qwen 11437

# Multiple instances of the same model (append suffix)
just exp-create mistral_v2 11438
```

Each command:
1. Spins up a container with that instance name
2. Mounts the shared `ollama_data` volume
3. Automatically pulls the specified model (if not already present)

### Manage Experimental Instances

Pull additional models into an instance:

```bash
just exp-pull mistral qwen2.5-coder  # Pull another model into mistral instance
```

Run a model on an instance:

```bash
just exp-run mistral mistral "Hello, world!"
just exp-run codellama codellama "Write a Python function to sort a list"
```

List models in an instance:

```bash
just exp-list mistral
```

Open a shell in an instance:

```bash
just exp-shell mistral
```

Tail logs:

```bash
just exp-logs mistral
```

### View All Instances

```bash
just exp-list-instances
```

Shows all running experimental instances with their status and port mappings.

### Stop and Clean Up

Remove an instance (stops container and removes volume):

```bash
just exp-remove mistral
```

## Suggested Models

See [SUGGESTED_MODELS.md](SUGGESTED_MODELS.md) for a comprehensive list of popular Ollama models with recommendations on when to use each.

### Quick Model Comparison

| Model | Size | Speed | Best For |
|-------|------|-------|----------|
| Mistral (7B) | ~4GB | Very Fast | Lightweight, general purpose |
| Codellama (7B) | ~4GB | Fast | Code generation and explanation |
| Deepseek-Coder (6.7B) | ~4GB | Very Fast | Code tasks |
| Qwen (7B) | ~4GB | Fast | Multilingual, excellent reasoning |
| Llama2 (7B) | ~4GB | Fast | General default |
| Dolphin-Mixtral | ~30GB | Moderate | Heavy-duty, complex reasoning |

## Example Workflows

### Experiment with 3 Different Models Running Simultaneously

```bash
# Terminal 1: Pull models into shared volume
just pull-model mistral
just pull-model codellama
just pull-model qwen

# Terminal 2: Spin up three instances (all using the same models)
just exp-create mistral 11435
just exp-create codellama 11436
just exp-create qwen 11437

# Terminal 3: Compare responses across instances
just exp-run mistral mistral "Explain neural networks"
just exp-run codellama codellama "Explain neural networks"
just exp-run qwen qwen "Explain neural networks"
```

All instances pull from the shared `ollama_data` volume — no duplication.

### Test Code Analysis Models

```bash
# Terminal 1: Start and pull CodeLlama
just up
just pull-model codellama

# Terminal 2: Create an experimental instance on a different port
just exp-create codellama 11435

# Terminal 3: Compare on different instances
just run-model codellama "Analyze this function..."
just exp-run codellama codellama "Analyze this function..."
```

### Development with Main Service

```bash
# Terminal 1: Start everything
just up

# Terminal 2: Jump into dev shell
just shell

# Inside the shell, call the main ollama API
curl http://ollama:11434/api/tags
curl http://ollama:11434/api/generate -d '{"model":"mistral","prompt":"Hi"}'
```

## API Endpoints

### From Host

- Main Ollama API: `http://localhost:11434`
- Experimental instances (e.g. mistral): `http://localhost:11435`
- Experimental instances (e.g. codellama): `http://localhost:11436`

### From Dev Container

- Main service: `http://ollama:11434`
- Experimental instances: `http://localhost:11435`, `http://localhost:11436`, etc. (or resolve by container name if needed)

## Volume Storage

Models are persisted in a shared podman volume:

- **Main service + all experimental instances**: `ollama_data`

This means:
- Models survive container restarts and rebuilds
- Pull once, run on all instances (efficient storage)
- All instances share the same model files

## Stopping Services

Stop everything:

```bash
just down
```

Stop a single service:

```bash
just stop-service ollama
```

Stop an experimental instance:

```bash
just exp-remove mistral
```

## Aider Integration & GPU Support

For detailed instructions on:
- **Connecting Aider** to local Ollama instances
- **GPU support** (NVIDIA, AMD ROCM, Intel Arc)
- **Performance optimization**

See [AIDER_GPU_SETUP.md](AIDER_GPU_SETUP.md).

Quick check: `just gpu-status` to verify GPU availability.

## Files and Structure

- `compose.yml`: Main services (ollama + dev)
- `Justfile`: Task recipes (build, run, manage instances)
- `docker/`: Dockerfiles for ollama and dev containers
- `SUGGESTED_MODELS.md`: Detailed model recommendations
- `AIDER_GPU_SETUP.md`: Guide to GPU support and Aider integration
- `AGENTS.md`: Info on the container architecture

## Notes

- Uses **podman** directly for experimental instances (not compose)
- Main service uses compose for consistency and easy orchestration
- **Shared storage**: All instances use the same `ollama_data` volume for efficient model storage
- Container isolation remains: each instance is independent despite sharing models
- Models are downloaded on-demand and cached in the shared volume
