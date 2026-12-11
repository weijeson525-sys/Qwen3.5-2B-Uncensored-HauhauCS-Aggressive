# Qwen3.5-2B-Uncensored-HauhauCS-Aggressive

> **Mirror note (GitHub):** This repository is a public-data mirror of the HuggingFace repository [HauhauCS/Qwen3.5-2B-Uncensored-HauhauCS-Aggressive](https://huggingface.co/HauhauCS/Qwen3.5-2B-Uncensored-HauhauCS-Aggressive) (model card + small files + download script). **Model weights (GGUF) are NOT stored in this GitHub repository.** Use [`download.sh`](./download.sh) to fetch them from HuggingFace (the upstream repo is public / not gated, no token needed). The original HuggingFace model card is reproduced below; file names and sizes were verified against the HuggingFace Files page on 2026-12-11.

## Downloading the weights

```bash
./download.sh            # default quant: Q4_K_M (1.27 GB), with size + sha256 verification
./download.sh Q6_K       # or Q8_0 / BF16
./download.sh --mmproj   # also fetch mmproj-Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-f16.gguf (668 MB, for vision)
./download.sh --list     # list available quants
```

## Files on HuggingFace (verified 2026-12-11)

| File | Size |
|------|------|
| `Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-Q4_K_M.gguf` | 1.27 GB |
| `Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-Q6_K.gguf` | 1.56 GB |
| `Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf` | 2.01 GB |
| `Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf` | 3.78 GB |
| `mmproj-Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-f16.gguf` | 668 MB |
| `README.md` | 3.02 kB |
| `.gitattributes` | 1.97 kB |

---

# Qwen3.5-2B-Uncensored-HauhauCS-Aggressive

Fully uncensored Qwen3.5-2B. Zero refusals across 465 prompts on the [HarmBench](https://huggingface.co/datasets/walledai/HarmBench) benchmark, with capabilities fully intact.

## Stats

| Metric | Value |
|--------|-------|
| Refusals | **0 / 465** |
| Base model | Qwen/Qwen3.5-2B |
| Method | Aggressive uncensoring |

## Specs

- **Parameters:** 2B
- **Context:** 262K tokens
- **Modality:** Multimodal (text, image, video)
- **License:** Apache 2.0

## Recommended Settings

| Parameter | Value |
|-----------|-------|
| Temperature | 0.7 |
| Top P | 0.9 |
| Top K | 40 |
| Repeat Penalty | 1.05 |

## Quants

| Quant | Size | Quality |
|-------|------|---------|
| BF16 | 3.6GB | Lossless |
| Q8_0 | 1.9GB | Near-lossless |
| Q6_K | 1.5GB | Excellent |
| Q4_K_M | 1.2GB | Good — recommended |

All quants include the mmproj for vision support.

## Usage

Works with llama.cpp, LM Studio, Jan, Ollama, and any GGUF-compatible runtime.

```bash
llama-cli -m Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-Q4_K_M.gguf --mmproj mmproj-Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-f16.gguf -p "Hello"
```

---

*Built by [HauhauCS](https://huggingface.co/HauhauCS) — uncensored models that actually work.*
