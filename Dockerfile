FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH=/usr/local/bin:/root/.cargo/bin:/root/.local/bin:/root/.bun/bin:$PATH

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    git \
    unzip \
    ripgrep \
    build-essential \
    pkg-config \
    libssl-dev \
    nodejs \
    npm \
  && rm -rf /var/lib/apt/lists/*

# Rust (stable, minimal profile) for building CLI tools when needed.
RUN curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable

# uv from Astral.
RUN curl -LsSf https://astral.sh/uv/install.sh | sh

# bun (for installing Codex) and pnpm (package manager).
RUN curl -fsSL https://bun.sh/install | bash \
  && npm install -g pnpm

# Codex CLI (OpenAI), installed via bun.
# Wrap it so `codex` runs with bun as the JS runtime.
RUN bun add -g @openai/codex \
  && printf '%s\n' \
    '#!/usr/bin/env bash' \
    'exec /root/.bun/bin/bun /root/.bun/bin/codex "$@"' \
    > /usr/local/bin/codex \
  && chmod +x /usr/local/bin/codex

WORKDIR /workspace
