#!/bin/bash
set -euo pipefail
source /usr/local/bin/utils.sh

echo "Instalando wireguard-tools (wg/wg-quick) e openresolv (resolvconf)..."
DEBIAN_FRONTEND=noninteractive apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends wireguard-tools openresolv || error_exit "Falha ao instalar wireguard-tools/openresolv"
echo "wireguard-tools e openresolv instalados com sucesso."
