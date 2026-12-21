#!/bin/bash

# Limpar cache (incluindo ficheiros ocultos, mantendo a pasta principal)
find /home/seilaeu/.cache/ -mindepth 1 -delete 2>/dev/null

# Limpar o lixo do utilizador
find /home/seilaeu/.local/share/Trash/ -mindepth 1 -delete 2>/dev/null

# Limpar o lixo da partição de dados (se existir)
rm -rf /mnt/dados/.Trash-* 2>/dev/null

