#!/bin/bash
set -euo pipefail

# Define variáveis
AWSCLI_URL="https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip"
AWSCLI_ZIP="awscli-exe-linux-x86_64.zip"

# Inclui o arquivo com as funções genéricas
source /usr/local/bin/utils.sh || { echo "Falha ao carregar /usr/local/bin/utils.sh"; exit 1; }

# Se já instalado no volume persistente, sai
AWS_BIN_DIR="$(get_pkg_bin_dir)"
AWS_CMD="${AWS_BIN_DIR}/aws"
if [ -x "$AWS_CMD" ]; then
    if aws_version_output=$("$AWS_CMD" --version 2>&1); then
        echo "AWS CLI já instalado: $aws_version_output"
        exit 0
    fi

    echo "Aviso: instalação existente do AWS CLI está quebrada em $AWS_CMD; reinstalando." >&2
    rm -f "$AWS_CMD" "${AWS_BIN_DIR}/aws_completer"
    rm -rf "${AWS_BIN_DIR}/aws-cli"
fi

# Baixa o AWS CLI
echo "Baixando AWS CLI..."
curl -fL --retry 5 --retry-all-errors --connect-timeout 10 -O "$AWSCLI_URL" || error_exit "Falha ao baixar o AWS CLI"

# Verifica se o arquivo zip foi baixado corretamente
if [ ! -f "$AWSCLI_ZIP" ]; then
    error_exit "O arquivo $AWSCLI_ZIP não foi encontrado."
fi

# Extrai o arquivo ZIP
echo "Extraindo o arquivo ZIP..."
unzip -q "$AWSCLI_ZIP" || error_exit "Falha ao extrair o arquivo ZIP"

# Verifica se o diretório de instalação foi criado
if [ ! -d "aws" ]; then
    error_exit "O diretório 'aws' não foi criado após a extração."
fi

# Instala o AWS CLI
echo "Instalando AWS CLI..."
./aws/install -i "${AWS_BIN_DIR}/aws-cli" -b "$AWS_BIN_DIR" || error_exit "Falha ao instalar o AWS CLI"

if [ ! -x "$AWS_CMD" ]; then
    error_exit "O binário do AWS CLI não foi encontrado em $AWS_CMD após a instalação."
fi

# Limpeza
echo "Limpando arquivos temporários..."
rm -rf "$AWSCLI_ZIP" aws || error_exit "Falha ao limpar arquivos temporários"

echo "Instalação do AWS CLI concluída com sucesso: $("$AWS_CMD" --version 2>&1)"
