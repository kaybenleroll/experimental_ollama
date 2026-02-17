set shell := ["bash", "-c"]

# ==============================================================================
# EXPERIMENTAL OLLAMA - Justfile Reference
# ==============================================================================
# A local Ollama development environment with podman, GPU support, and dynamic
# experimental instances. All instances share the ollama_data volume for
# efficient model storage.
#
# Quick start:
#   just up                          # Start main services
#   just pull-model codellama        # Pull a model
#   just exp-create codellama 11435  # Create an experimental instance
#
# ==============================================================================

# ==============================================================================
# Configuration
# ==============================================================================
compose := "podman compose"
default_model := env_var_or_default("OLLAMA_MODEL",
  "qwen2.5-coder:14b")

# ==============================================================================
# Lifecycle - Start/Stop All Services
# ==============================================================================

# Build images and start all services (default)
default: up

# Build images (if needed) and start all services
up:
  {{compose}} up -d --build

# Start services without rebuilding
start:
  {{compose}} up -d

# Restart all services (stop and start)
restart:
  {{compose}} down
  {{compose}} up -d

# Stop all services (keep containers and volumes)
stop:
  {{compose}} stop

# Stop and remove all services (destructive)
down:
  {{compose}} down

# Show status of all compose services
ps:
  {{compose}} ps

# ==============================================================================
# Services - Shell Access & Logs
# ==============================================================================

# Open bash shell in dev container
shell:
  {{compose}} exec dev bash

# Open bash shell in main ollama container
ollama-shell:
  {{compose}} exec ollama bash

# Tail service logs
logs service="ollama":
  # Examples: just logs dev | just logs ollama
  {{compose}} logs -f {{service}}

# Stop a single service
stop-service service:
  # Example: just stop-service ollama
  {{compose}} stop {{service}}

# Start a single service
start-service service:
  # Example: just start-service dev
  {{compose}} up -d {{service}}

# ==============================================================================
# Main Service - Ollama Operations
# Port 11434, shared ollama_data volume
# ==============================================================================

# Pull a model into shared volume
pull-model model:
  # Examples: just pull-model mistral | just pull-model codellama
  {{compose}} exec ollama ollama pull {{model}}

# Run a model with optional prompt
run-model model=default_model prompt="":
  # Examples: just run-model mistral
  # or: just run-model mistral "What is AI?"
  {{compose}} exec ollama ollama run {{model}} {{prompt}}

# List all models in shared volume
list-models:
  {{compose}} exec ollama ollama list

# Run raw ollama CLI command
ollama-cli +args:
  # Examples: just ollama-cli show mistral | just ollama-cli rm mistral
  {{compose}} exec ollama ollama {{args}}

# ==============================================================================
# Experimental Instances - Dynamic Ollama on Different Ports
# ==============================================================================
# All instances share the ollama_data volume for efficient storage

# Create experimental instance
exp-create model_name port model_to_pull="":
  # Examples: just exp-create mistral 11435
  # or: just exp-create test 11436 codellama
  # Note: shared ollama_data volume and GPU enabled
  @if [ -z "{{model_to_pull}}" ]; then \
    model_to_pull="{{model_name}}"; \
  fi; \
  podman run -d \
    --name ollama_{{model_name}} \
    --gpus all \
    -p {{port}}:11434 \
    -v ollama_data:/root/.ollama \
    $({{compose}} images -q ollama) \
    serve; \
  echo "Instance ollama_{{model_name}} started on port {{port}}"; \
  echo "  (using shared ollama_data volume)"; \
  sleep 2; \
  podman exec ollama_{{model_name}} ollama pull $$model_to_pull && \
  echo "Model $$model_to_pull pulled"

# Stop and remove an experimental instance
exp-remove name:
  # Example: just exp-remove mistral
  podman stop ollama_{{name}} || true
  podman rm ollama_{{name}} || true
  @echo "Instance ollama_{{name}} removed"

# Pull a model into an experimental instance
exp-pull name model:
  # Example: just exp-pull mistral qwen
  podman exec ollama_{{name}} ollama pull {{model}}

# Run a model on an experimental instance
exp-run name model prompt="":
  # Example: just exp-run mistral mistral "Hello world"
  podman exec ollama_{{name}} ollama run {{model}} {{prompt}}

# List models in an experimental instance
exp-list name:
  # Example: just exp-list mistral
  podman exec ollama_{{name}} ollama list

# Open bash shell in an experimental instance
exp-shell name:
  # Example: just exp-shell mistral
  podman exec -it ollama_{{name}} bash

# Tail logs for an experimental instance
exp-logs name:
  # Example: just exp-logs mistral
  podman logs -f ollama_{{name}}

# List all running experimental instances
exp-list-instances:
  podman ps -a --filter "name=ollama_"

# ==============================================================================
# GPU Support - NVIDIA (with CUDA 13.0+)
# ==============================================================================

# Check NVIDIA GPU status
gpu-status:
  # Shows GPU model, memory, utilization, and temperature
  @which nvidia-smi > /dev/null && nvidia-smi || \
    echo "nvidia-smi not found. Check NVIDIA driver" && \
    echo "and nvidia-container-toolkit installation"

# Monitor GPU live
gpu-monitor:
  # Ctrl+C to exit
  @nvidia-smi -l 1

# Test GPU by pulling mistral and running inference
gpu-test:
  # Check if GPU Memory > 14MiB after test
  @echo "Testing GPU access..." && \
  {{compose}} exec ollama ollama pull mistral && \
  {{compose}} exec ollama ollama run mistral "test" && \
  echo "" && \
  echo "GPU Test Complete. Check output below:" && \
  echo "If GPU Memory > 14MiB in Processes, GPU is working." && \
  nvidia-smi | grep -A1 "Processes"

# ==============================================================================
# API Helpers - Direct HTTP Calls
# ==============================================================================

# Call Ollama API endpoint
curl-ollama endpoint="/api/tags" data="":
  # Examples: just curl-ollama /api/tags
  # or: just curl-ollama /api/generate '{"model":"mistral","prompt":"hi"}'
  {{compose}} exec dev bash -lc 'if [ -n "{{data}}" ]; then \
    curl -s http://ollama:11434{{endpoint}} -d "{{data}}"; \
  else \
    curl -s http://ollama:11434{{endpoint}}; \
  fi'

# ==============================================================================
# Build - Image Management
# ==============================================================================

# Build only the dev container image
build-dev:
  {{compose}} build dev

# Build only the ollama container image
build-ollama:
  {{compose}} build ollama

# Build all container images without starting services
build-all:
  {{compose}} build
