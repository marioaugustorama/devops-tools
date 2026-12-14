#!/bin/bash
set -euo pipefail

source /usr/local/bin/utils.sh

NODE_MAJOR="${NODE_MAJOR:-22}"
CODEX_PACKAGE="${CODEX_PACKAGE:-@openai/codex}"

if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1 && command -v codex >/dev/null 2>&1; then
  echo "Node.js e Codex já presentes."
  exit 0
fi

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo "Configurando NodeSource para Node.js ${NODE_MAJOR}.x..."
  curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash - || \
    error_exit "Falha ao configurar o repositório NodeSource"
fi

echo "Instalando Node.js..."
DEBIAN_FRONTEND=noninteractive apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends nodejs || \
  error_exit "Falha ao instalar o pacote nodejs"

if ! command -v codex >/dev/null 2>&1; then
  echo "Instalando Codex CLI via npm..."
  npm install -g "$CODEX_PACKAGE" || error_exit "Falha ao instalar o Codex CLI"
fi

echo "Node.js $(node -v) e Codex $(codex --version) instalados com sucesso."
