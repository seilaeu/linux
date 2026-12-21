#!/usr/bin/env bash

# Verifica se a diretoria existe antes de tentar limpar
if [ -d "/root/.cache" ]; then
    rm -rf /root/.cache/*
    rm -rf /root/.cache/.[!.]*
fi
