#!/bin/bash

# Limpar cache (incluindo ficheiros ocultos, mantendo a pasta principal)
find /home/seilaeu/.cache/ -mindepth 1 -delete 2>/dev/null

# Limpar o lixo na diretoria local do utilizador
find /home/seilaeu/.local/share/Trash/ -mindepth 1 -delete 2>/dev/null

# Limpar o lixo na diretoria /mnt/dados (substitui 1000 pelo teu UID, se necessário)
find /mnt/dados/.Trash-1000/ -mindepth 1 -delete 2>/dev/null

