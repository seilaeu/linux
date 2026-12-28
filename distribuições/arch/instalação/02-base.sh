#!/bin/bash
set -e

pausa() {
    printf "\n"
    read -p "Pressione [Enter] para continuar..."
}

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
nano /mnt/etc/fstab

printf "\n--- A entrar no chroot ---\n"
pausa
arch-chroot /mnt /bin/bash


