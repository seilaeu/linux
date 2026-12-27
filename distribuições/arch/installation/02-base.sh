#!/bin/bash
set -e

printf "\n--- A otimizar mirrors ---\n"
pacman -Sy --noconfirm reflector rsync
reflector --verbose --country Portugal,Spain,France --latest 10 --protocol https --sort rate --save /etc/pacman.d/mirrorlist

printf "\n--- A instalar o sistema base ---\n"
pacstrap -Ki /mnt base linux linux-firmware-amdgpu linux-firmware-realtek amd-ucode sudo nano

# Evitar entrada duplicada do amd-ucode no GRUB
mkdir -p /mnt/etc/default
printf '\nGRUB_EARLY_INITRD_LINUX_STOCK=""\n' >> /mnt/etc/default/grub

genfstab -U /mnt >> /mnt/etc/fstab

printf "\n--- Verifica o /etc/fstab (guarda e sai do nano para continuar) ---\n"
sleep 3
nano /mnt/etc/fstab

printf "\n--- A entrar no chroot ---\n"
arch-chroot /mnt /bin/bash
