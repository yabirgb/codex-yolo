#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./run-codex.sh /path/to/workspace [codex args...]

Runs Codex inside a container with the workspace mounted at /workspace.
You can pass any additional Codex CLI args after the path.
EOF
}

if [[ "${1-}" == "" || "${1-}" == "-h" || "${1-}" == "--help" ]]; then
  usage
  exit 1
fi

HOST_PATH="$1"
shift

if [[ ! -d "$HOST_PATH" ]]; then
  echo "Workspace path not found: $HOST_PATH" >&2
  exit 1
fi

HOST_PATH="$(cd "$HOST_PATH" && pwd)"
IMAGE_NAME="${CODEX_IMAGE:-codex-yolo}"

if ! docker image inspect "$IMAGE_NAME" >/dev/null 2>&1; then
  docker build -t "$IMAGE_NAME" .
fi

docker run --rm -it \
  -e OPENAI_API_KEY \
  -v "$HOME/.codex":/root/.codex:rw \
  -v "$HOST_PATH":/workspace \
  -w /workspace \
  "$IMAGE_NAME" \
  codex --dangerously-bypass-approvals-and-sandbox "$@"
