#!/bin/bash

REPO_DIR="/mnt/dados/linux"

if [ ! -d "$REPO_DIR/.git" ]; then
    echo "Erro: Repositório Git não encontrado em $REPO_DIR"
    exit 1
fi

cd "$REPO_DIR" || exit 1

git status

# Permite passar uma mensagem personalizada ou usa "updating file" por defeito
MSG="${1:-updating file}"

git add --all
if git commit -m "$MSG"; then
    git push -u origin main
    echo "Alterações enviadas com sucesso!"
else
    echo "Nenhuma alteração nova para enviar."
fi
