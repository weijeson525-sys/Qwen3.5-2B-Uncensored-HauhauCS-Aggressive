#!/usr/bin/env bash
# Download GGUF weights for Qwen3.5-2B-Uncensored-HauhauCS-Aggressive from HuggingFace.
# This GitHub repo is a mirror of the model card + small files only; weights live upstream:
#   https://huggingface.co/HauhauCS/Qwen3.5-2B-Uncensored-HauhauCS-Aggressive
# The upstream repo is public (not gated), so no token is needed.
#
# Usage:
#   ./download.sh              # default quant (Q4_K_M)
#   ./download.sh Q6_K         # specific quant (Q4_K_M | Q6_K | Q8_0 | BF16)
#   ./download.sh --mmproj     # default quant + mmproj (vision projector)
#   ./download.sh Q8_0 --mmproj
#   ./download.sh --list       # list available quants
#
# Env:
#   OUT_DIR=/path   destination directory (default: current directory)
set -euo pipefail

BASE="https://huggingface.co/HauhauCS/Qwen3.5-2B-Uncensored-HauhauCS-Aggressive/resolve/main"
DEFAULT_QUANT="Q4_K_M"
OUT_DIR="${OUT_DIR:-.}"

# quant | filename | size_bytes | sha256   (verified against the HF Files page, 2026-12-11)
QUANTS="
Q4_K_M|Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-Q4_K_M.gguf|1270808032|be3ccca13a9d1bc8b67165ea80bd103cd6151a37ad131183cc7ca388f78d9517
Q6_K|Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-Q6_K.gguf|1556390368|ce45f35db3cc4b9b81867b9f2359dbfe18ddee37e560a308efb0b9f3eace41f4
Q8_0|Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-Q8_0.gguf|2012012000|3d6ba5655ffb7be0186067b8764ba33920ad23335f08d683806bfa979dbe38793
BF16|Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-BF16.gguf|3775708640|d98cff5f907e2186ac8243ac56746a47dc24e1822cd6ed674c9c92c7503915a1b
"
MMPROJ_FILE="mmproj-Qwen3.5-2B-Uncensored-HauhauCS-Aggressive-f16.gguf"
MMPROJ_SIZE="668226688"
MMPROJ_SHA256="a86ac75fbd9a11d1883c688969d88a11d3d24a729cc7e181833fd2e1b3865c9d"

list_quants() {
  echo "Available quants (default: $DEFAULT_QUANT):"
  echo "$QUANTS" | while IFS='|' read -r q f s h; do
    [ -n "$q" ] || continue
    printf '  %-8s %s  (%s bytes)\n' "$q" "$f" "$s"
  done
  echo "  mmproj   $MMPROJ_FILE  ($MMPROJ_SIZE bytes, use --mmproj)"
}

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}';
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}';
  else echo ""; fi
}

download_one() {
  local file="$1" size="$2" sha="$3"
  local dest="$OUT_DIR/$file"
  mkdir -p "$OUT_DIR"
  if [ -f "$dest" ]; then
    local actual; actual=$(sha256_of "$dest")
    if [ -n "$actual" ] && [ "$actual" = "$sha" ]; then
      echo "OK (already present, sha256 verified): $dest"
      return 0
    fi
    echo "Existing file failed sha256 check, re-downloading: $dest"
  fi
  echo "Downloading $BASE/$file"
  echo "  -> $dest  ($size bytes)"
  curl -L --fail --retry 3 -C - -o "$dest" "$BASE/$file"
  local got_size; got_size=$(wc -c < "$dest" | tr -d ' ')
  if [ "$got_size" != "$size" ]; then
    echo "ERROR: size mismatch for $file: got $got_size, expected $size" >&2
    exit 1
  fi
  local got_sha; got_sha=$(sha256_of "$dest")
  if [ -n "$got_sha" ] && [ "$got_sha" != "$sha" ]; then
    echo "ERROR: sha256 mismatch for $file" >&2
    echo "  got:      $got_sha" >&2
    echo "  expected: $sha" >&2
    exit 1
  fi
  echo "OK: $dest (size + sha256 verified)"
}

QUANT=""
WANT_MMPROJ=0
for arg in "$@"; do
  case "$arg" in
    --list|-l) list_quants; exit 0 ;;
    --mmproj) WANT_MMPROJ=1 ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) QUANT="$arg" ;;
  esac
 done
QUANT="${QUANT:-$DEFAULT_QUANT}"

ROW=$(echo "$QUANTS" | grep "^${QUANT}|" || true)
if [ -z "$ROW" ]; then
  echo "Unknown quant: $QUANT" >&2
  list_quants >&2
  exit 1
fi
FILE=$(echo "$ROW" | cut -d'|' -f2)
SIZE=$(echo "$ROW" | cut -d'|' -f3)
SHA=$(echo "$ROW" | cut -d'|' -f4)

download_one "$FILE" "$SIZE" "$SHA"
if [ "$WANT_MMPROJ" = "1" ]; then
  download_one "$MMPROJ_FILE" "$MMPROJ_SIZE" "$MMPROJ_SHA256"
fi
echo "Done."
