# Codex in a container (YOLO mode)

This setup runs Codex inside a container with a single host path mounted at
`/workspace`. You can pass any Codex CLI flags after the path. The container
includes ripgrep, Rust, and `uv`.

## Requirements
- Docker (or a Docker-compatible runtime)
- An OpenAI API key in `OPENAI_API_KEY`

## Build + run
```bash
export OPENAI_API_KEY="..."
./run-codex.sh /path/to/your/project
```

Pass extra Codex flags after the path:
```bash
./run-codex.sh /path/to/your/project --model gpt-5
```

## What this does
- Builds an image from `Dockerfile` (first run only).
- Runs Codex with `--dangerously-bypass-approvals-and-sandbox` inside the
  container.
- Mounts your chosen path to `/workspace` in the container.
- Mounts your local `~/.codex` into the container so it can use and update
  `~/.codex/auth.json` if present.

## Notes
- This does not mount your home directory by default.
- If you want a different image tag, set `CODEX_IMAGE`:
  `CODEX_IMAGE=codex-yolo:dev ./run-codex.sh /path`.
