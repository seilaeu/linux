#!/bin/bash

if [ -d /mnt/dados/pessoal ] && [ "$(ls -A /mnt/dados/pessoal)" ]; then
    echo "A sincronizar /mnt/dados/pessoal com o Google Drive..."
    rclone sync /mnt/dados/pessoal gdrive:pessoal -P
    echo "Sincronização concluída!"
else
    echo "Erro: A pasta /mnt/dados/pessoal não está montada ou está vazia."
    exit 1
fi
