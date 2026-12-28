#!/bin/bash
set -e

LOG_FILE="/tmp/arch-install.log"

iniciar_log() {
    exec 3>&1 4>&2
    exec > >(tee -a "$LOG_FILE") 2>&1
}

parar_log() {
    exec 1>&3 2>&4
    exec 3>&- 4>&-
    sleep 0.1
}

pausa() {
    printf "\n"
    read -p "Pressione [Enter] para continuar..."
}

iniciar_log
echo "=== FASE 2 (BASE): $(date) ==="

# Garante que as partições do 01-preparar.sh estão montadas
if ! mountpoint -q /mnt || ! mountpoint -q /mnt/boot/efi; then
    echo "Erro: /mnt ou /mnt/boot/efi não estão montados. Corre primeiro o 01-preparar.sh."
    exit 1
fi

printf "\n--- A otimizar mirrors ---\n"
cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak
if ! reflector --verbose --country Portugal,Spain,France --latest 10 --protocol https --sort rate --save /etc/pacman.d/mirrorlist; then
    echo "Aviso: O reflector falhou. A restaurar a lista de mirrors original..."
    cp /etc/pacman.d/mirrorlist.bak /etc/pacman.d/mirrorlist
fi
pausa

printf "\n--- A instalar o sistema base ---\n"
pacstrap -Ki /mnt base linux linux-firmware-amdgpu linux-firmware-realtek amd-ucode btrfs-progs sudo nano
pausa

printf "\n--- A gerar /etc/fstab ---\n"
genfstab -U /mnt > /mnt/etc/fstab

printf "\n--- Verifica o /etc/fstab (guarda e sai do nano para continuar) ---\n"
pausa
parar_log
nano /mnt/etc/fstab

# Transferir log acumulado para o novo sistema antes de entrar no chroot
mkdir -p /mnt/var/log
if [ -f "$LOG_FILE" ]; then
    cp "$LOG_FILE" /mnt/var/log/arch-install.log
fi

# Copiar scripts seguintes para /mnt/root antes de entrar no chroot
DIR_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp "$DIR_SCRIPTS/03-sistema.sh" "$DIR_SCRIPTS/04-desktop.sh" /mnt/root/
chmod +x /mnt/root/03-sistema.sh /mnt/root/04-desktop.sh

printf "\n--- A entrar no chroot (corre ./03-sistema.sh) ---\n"
pausa
arch-chroot /mnt /bin/bash
