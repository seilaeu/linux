#!/bin/bash
set -e

DIR_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="/tmp/arch-install.log"

echo "=== INÍCIO DA INSTALAÇÃO: $(date) ===" > "$LOG_FILE"

FICHEIROS_NECESSARIOS=(
    "01-preparar.sh"
    "02-base.sh"
    "03-sistema.sh"
    "04-desktop.sh"
)

printf "=== A verificar ficheiros de instalação ===\n"
for ficheiro in "${FICHEIROS_NECESSARIOS[@]}"; do
    if [ ! -f "$DIR_SCRIPTS/$ficheiro" ]; then
        echo "Erro: Ficheiro '$ficheiro' não encontrado em $DIR_SCRIPTS."
        exit 1
    fi
done
echo "Todos os scripts encontrados."

chmod +x "$DIR_SCRIPTS"/*.sh

printf "\n======================================================\n"
printf "FASE 1: Preparação do Disco e Partições (01-preparar.sh)\n"
printf "======================================================\n"
script -e -q -f -a -c "$(printf '%q' "$DIR_SCRIPTS/01-preparar.sh")" "$LOG_FILE"

printf "\n======================================================\n"
printf "FASE 2: Instalação do Sistema Base (02-base.sh)\n"
printf "======================================================\n"
script -e -q -f -a -c "$(printf '%q' "$DIR_SCRIPTS/02-base.sh")" "$LOG_FILE"

printf "\n=== A finalizar registo e a limpar scripts temporários de /mnt/root ===\n"
if [ -d /mnt/var/log ]; then
    cp "$LOG_FILE" /mnt/var/log/arch-install.log
    echo "=== FIM DA FASE LIVE/CHROOT: $(date) ===" >> /mnt/var/log/arch-install.log
fi
rm -f /mnt/root/03-sistema.sh /mnt/root/04-desktop.sh
umount -R /mnt
echo "Limpeza e desmontagem concluídas. Já podes reiniciar com: reboot"
