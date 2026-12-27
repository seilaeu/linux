#!/bin/bash
set -e

pausa() {
    printf "\n"
    read -p "Pressione [Enter] para continuar..."
}

printf "\n--- A otimizar mirrors ---\n"
reflector --verbose --country Portugal,Spain,France --latest 10 --protocol https --sort rate --save /etc/pacman.d/mirrorlist
pausa

printf "\n--- A instalar o sistema base ---\n"
pacstrap -Ki /mnt base linux linux-firmware-amdgpu linux-firmware-realtek amd-ucode btrfs-progs sudo nano
pausa

genfstab -U /mnt >> /mnt/etc/fstab

printf "\n--- Verifica o /etc/fstab (guarda e sai do nano para continuar) ---\n"
pausa
nano /mnt/etc/fstab

printf "\n--- A entrar no chroot ---\n"
pausa
arch-chroot /mnt /bin/bash
