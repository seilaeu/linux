#!/bin/bash

ORIGEM="/mnt/dados/pessoal"
DESTINO="gdrive:Pessoal"

if [ -d "$ORIGEM" ] && [ "$(ls -A "$ORIGEM")" ]; then
    echo "A sincronizar $ORIGEM com o Google Drive..."

    if rclone sync "$ORIGEM" "$DESTINO" -P; then
        echo "Sincronização concluída com sucesso!"
    else
        echo "Erro: A sincronização falhou." >&2
        exit 1
    fi
else
    echo "Erro: A pasta $ORIGEM não está montada ou está vazia." >&2
    exit 1
fi
