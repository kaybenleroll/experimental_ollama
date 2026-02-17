# Suggested Ollama Models

This document outlines popular Ollama models, their characteristics, and use cases.

## General-Purpose / Chat

### llama2 (7B, 13B, 70B)
- **Best for**: General conversation, writing, reasoning
- **Size**: 7B (~4GB), 13B (~8GB), 70B (~40GB)
- **Speed**: Fast (7B), Moderate (13B), Slow (70B)
- **Quality**: Good general capability, solid reasoning
- **Use case**: Default choice if unsure; good balance of quality and speed

### Mistral (7B)
- **Best for**: Instruction following, creative tasks, coding
- **Size**: 7B (~4GB)
- **Speed**: Very fast
- **Quality**: Excellent quality despite small size
- **Use case**: Lightweight yet capable; great for resource-constrained setups

### Neural-Chat (7B)
- **Best for**: Conversational AI, customer service, chatbots
- **Size**: 7B (~4GB)
- **Speed**: Fast
- **Quality**: Fine-tuned for dialogue, very natural responses
- **Use case**: When conversational quality matters most

### OpenChat (3.5B)
- **Best for**: Lightweight chat, edge deployment
- **Size**: 3.5B (~2GB)
- **Speed**: Extremely fast
- **Quality**: Surprisingly good for size
- **Use case**: Resource-limited environments, fast iteration

## Code-Focused

### Codellama (7B, 13B, 34B)
- **Best for**: Code generation, explanation, debugging
- **Size**: 7B (~4GB), 13B (~8GB), 34B (~20GB)
- **Speed**: Fast (7B), Moderate (13B), Slower (34B)
- **Quality**: State-of-the-art for code tasks
- **Use case**: Programming tasks, code review, function generation

### Deepseek-Coder (1.3B, 6.7B, 33B)
- **Best for**: Code completion and generation
- **Size**: Ranges from 1.3B to 33B
- **Speed**: Very fast to moderate
- **Quality**: Excellent for code, multilingual support
- **Use case**: Code-first workflows, quick coding tasks

## Specialized / Efficient

### Qwen (1.8B, 7B, 14B, 32B, 72B)
- **Best for**: Multilingual tasks, especially Chinese; strong general performance
- **Size**: Multiple options from 1.8B to 72B
- **Speed**: Fast to moderate
- **Quality**: Excellent multilingual reasoning
- **Use case**: If supporting non-English content; very capable across sizes

### Orca-Mini (3B, 7B, 13B)
- **Best for**: Lightweight reasoning without resource constraints
- **Size**: 3B (~2GB), 7B (~4GB), 13B (~8GB)
- **Speed**: Fast
- **Quality**: Good reasoning for size; trained on reasoning tasks
- **Use case**: When you need thinking capability but limited resources

### Dolphin-Mixtral (8x22B Mixture of Experts)
- **Best for**: Complex reasoning, multiple domains
- **Size**: 8x22B (~80GB MoE, uses ~30GB active)
- **Speed**: Moderate to slow
- **Quality**: Excellent general capability, very strong
- **Use case**: Heavyweight option when you have resources; complex tasks

## Quick Reference Table

| Model | Size | Speed | Quality | Best For |
|-------|------|-------|---------|----------|
| llama2 (7B) | ~4GB | Fast | Good | General default |
| Mistral (7B) | ~4GB | Very Fast | Excellent | Lightweight, fast |
| Neural-Chat (7B) | ~4GB | Fast | Excellent | Conversation |
| Codellama (7B) | ~4GB | Fast | State-of-art | Code tasks |
| Deepseek-Coder (6.7B) | ~4GB | Very Fast | Excellent | Code |
| Qwen (7B) | ~4GB | Fast | Excellent | Multilingual |
| Orca-Mini (7B) | ~4GB | Fast | Good | Resource-aware |
| Dolphin-Mixtral | ~30GB | Moderate | Excellent | Heavy-duty |

## Recommendation Strategy

- **Starting out**: Try `Mistral` or `Neural-Chat` (7B) — fast, capable, lightweight
- **Code work**: Start with `Codellama (7B)` or `Deepseek-Coder (6.7B)`
- **Chinese/multilingual**: `Qwen (7B)` or larger
- **Maximum quality**: `Dolphin-Mixtral` if you have 40GB+ VRAM
- **Experimenting**: Spin up multiple instances with different models using just recipes

## Downloading

Pull any model with:
```bash
just pull-model <model>
# e.g.
just pull-model mistral
just pull-model codellama
```

Models are stored in the Ollama volume and persist across container restarts.
