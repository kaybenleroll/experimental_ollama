# Aider Integration & GPU Setup

## Connecting Aider to Ollama

[Aider](https://aider.chat/) is a powerful CLI code editor that integrates with various LLM backends, including local Ollama instances.

### Installation

```bash
pip install aider-chat
```

### Configure Aider for Local Ollama

Aider supports OpenAI-compatible APIs. Since Ollama provides an OpenAI-compatible endpoint, you can connect directly.

#### Option 1: Command-line Flags

Run aider with the main Ollama service (port 11434):

```bash
aider --model ollama/mistral --base-url http://localhost:11434/v1
```

Or with an experimental instance:

```bash
aider --model ollama/codellama --base-url http://localhost:11435/v1
```

#### Option 2: Environment Variables

Set environment variables and run aider without flags:

```bash
export AIDER_MODEL=ollama/mistral
export AIDER_API_KEY=ollama  # Dummy key (required but unused)
export OPENAI_API_BASE=http://localhost:11434/v1

aider
```

#### Option 3: Configuration File

Create `~/.aiderrc` or `~/.config/aider/.aiderrc`:

```ini
[default]
model = ollama/mistral
base-url = http://localhost:11434/v1
api-key = ollama

[experimental-code]
model = ollama/codellama
base-url = http://localhost:11435/v1
api-key = ollama
```

Then run with the profile:

```bash
aider --config-profile default
# or
aider --config-profile experimental-code
```

### Model Recommendations for Aider

**For general code editing:**
- `ollama/mistral` - Fast, good at instruction following
- `ollama/qwen` - Good multilingual support and reasoning

**For code-specific tasks:**
- `ollama/codellama` - Purpose-built for code
- `ollama/deepseek-coder` - Excellent code generation

**For heavyweight tasks (if you have resources):**
- `ollama/dolphin-mixtral` - Complex reasoning and refactoring

### Typical Workflow

```bash
# Terminal 1: Start the services
cd ~/workspace/experimental_ollama
just up

# Terminal 2: In another terminal, start aider
just shell
# (or from host)
aider --model ollama/mistral --base-url http://localhost:11434/v1 path/to/your/code
```

### Troubleshooting Aider + Ollama

**"Connection refused" error:**
- Ensure `just up` has completed and ollama is running
- Check: `curl http://localhost:11434/api/tags`

**"Model not found" error:**
- Pull the model first: `just pull-model mistral`
- Verify it's available: `just list-models`

**Slow responses:**
- Check GPU is being used (see GPU section below)
- Try a smaller model (7B instead of 13B)
- Use experimental instances to isolate model testing

## GPU Support

Ollama can leverage GPUs for significant speedup. Setup depends on your GPU type.

### Check for GPU

First, verify your system has a GPU:

```bash
# NVIDIA
nvidia-smi

# AMD (ROCM)
rocm-smi

# Intel Arc
clinfo
```

### NVIDIA GPUs (Recommended)

#### Prerequisites

1. Install NVIDIA Container Toolkit:

```bash
# Ubuntu/Debian
distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | \
  sudo tee /etc/apt/sources.list.d/nvidia-docker.list
sudo apt-get update && sudo apt-get install -y nvidia-container-toolkit
sudo systemctl restart docker
```

2. Configure podman to use nvidia runtime:

```bash
# For podman, ensure nvidia-container-runtime is available
which nvidia-container-runtime
```

#### Enable GPU in compose.yml

Update the ollama service in `compose.yml`:

```yaml
ollama:
  <<: *ollama_template
  container_name: ollama
  ports:
    - "11434:11434"
  volumes:
    - ollama_data:/root/.ollama
  deploy:
    resources:
      reservations:
        devices:
          - driver: nvidia
            count: 1  # or count: all for multiple GPUs
            capabilities: [gpu]
```

Or for podman (with different syntax):

```yaml
ollama:
  <<: *ollama_template
  container_name: ollama
  ports:
    - "11434:11434"
  volumes:
    - ollama_data:/root/.ollama
  environment:
    - NVIDIA_VISIBLE_DEVICES=all
```

#### Enable GPU for Experimental Instances

Update the `exp-create` recipe in `Justfile`:

```just
exp-create model_name port model_to_pull="":
	@if [ -z "{{model_to_pull}}" ]; then \
		model_to_pull="{{model_name}}"; \
	fi; \
	podman volume create ollama_{{model_name}} || true; \
	podman run -d \
		--name ollama_{{model_name}} \
		--gpus all \
		-p {{port}}:11434 \
		-v ollama_{{model_name}}:/root/.ollama \
		$({{compose}} images -q ollama) \
		serve; \
	echo "Instance ollama_{{model_name}} started on port {{port}} with GPU support"; \
	sleep 2; \
	podman exec ollama_{{model_name}} ollama pull $$model_to_pull && \
	echo "Model $$model_to_pull pulled"
```

### AMD GPUs (ROCM)

Set environment variables before starting:

```bash
export OLLAMA_GPU=rocm
just up
```

Or in `compose.yml`:

```yaml
ollama:
  <<: *ollama_template
  environment:
    - OLLAMA_GPU=rocm
```

### Verify GPU Usage

Check if Ollama is using GPU:

```bash
# Inside ollama container
just ollama-shell

# Check if GPU is detected
ollama list
# Look for GPU info in output

# Or check system
nvidia-smi -l 1  # Monitor GPU in real-time
```

### Performance Tips

1. **Monitor GPU**: Keep `nvidia-smi -l 1` running in a separate terminal while testing
2. **Model size matters**: Larger models (13B, 34B) benefit more from GPU
3. **Offload layers**: Ollama automatically offloads layers to GPU; watch the startup logs
4. **Batch size**: The first inference is slower (model loading); subsequent calls are faster

### Troubleshooting GPU

**GPU not detected:**
```bash
# Check container runtime
podman run --rm --gpus all ubuntu nvidia-smi

# If error, nvidia-container-runtime may not be installed
```

**Models still slow:**
- Some layers may not be offloading; check logs: `just logs-ollama | grep gpu`
- Smaller models (7B) may not see as much benefit as larger ones (13B+)
- CPU fallback is still functional but slower

**CUDA out of memory:**
- Use a smaller model
- Reduce batch size (set `OLLAMA_NUM_PARALLEL=1` env var)
- Try splitting work across multiple experimental instances

## Combining Aider + GPU + Ollama

Optimal setup for productive coding:

```bash
# Terminal 1: Start services with GPU
just up
# (confirm GPU is detected in logs)

# Terminal 2: Monitor GPU
nvidia-smi -l 1

# Terminal 3: Run aider with code model on GPU
aider --model ollama/codellama --base-url http://localhost:11434/v1 src/
```

With GPU enabled and CodeLlama, you should see fast, capable code assistance locally.
