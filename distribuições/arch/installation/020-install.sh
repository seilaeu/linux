#! /bin/bash

echo
echo
echo

echo "Escolher os sites mais rápidos"

echo
echo
echo

pacman -Syy

echo
echo
echo

pacman -S reflector rsync --needed

echo
echo
echo

sleep 7

reflector --verbose --country Portugal --sort rate --save /etc/pacman.d/mirrorlist 

echo
echo
echo

sleep 7

echo "Instalar o sistema base"

echo
echo
echo

pacstrap -Ki /mnt/ base linux linux-firmware-amdgpu linux-firmware-realtek amd-ucode sudo nano

echo
echo
echo

# Serve para o GRUB não adicionar o ficheiro amd-ucode ao seu ficheiro de configuração
echo "" >> /mnt/etc/default/grub
echo 'GRUB_EARLY_INITRD_LINUX_STOCK=""' >> /mnt/etc/default/grub

genfstab -U /mnt >> /mnt/etc/fstab

echo "Verificar o ficheiro /etc/fstab"

echo
echo
echo

sleep 7

nano /mnt/etc/fstab 

echo
echo
echo

echo "Mudar a raiz para a directoria mnt"

echo
echo
echo

sleep 7

arch-chroot -S /mnt /bin/bash
