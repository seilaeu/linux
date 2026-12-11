#! /bin/bash

echo
echo
echo

echo "Definir o fuso horário para Lisboa"

ln -sfv /usr/share/zoneinfo/Europe/Lisbon /etc/localtime

hwclock --systohc

echo
echo
echo

sleep 7

echo "Localização"

echo
echo
echo

echo "pt_PT.UTF-8 UTF-8" | tee /etc/locale.gen

locale-gen 

echo
echo
echo

sleep 7

echo "Definir idioma"

echo
echo
echo

echo "LANG=pt_PT.UTF-8" | tee /etc/locale.conf

echo
echo
echo

sleep 7

echo "Definir o tipo de letra e teclado no terminal"

echo
echo
echo

echo "KEYMAP=pt-latin9" | tee  /etc/vconsole.conf
echo "FONT=lat1-16" | tee -a /etc/vconsole.conf
echo "FONT_MAP=8859-1" | tee -a /etc/vconsole.conf

echo
echo
echo

sleep 7

echo "Configuração da rede"

echo
echo
echo

echo arch | tee /etc/hostname

echo
echo
echo

echo "127.0.0.1	localhost" | tee /etc/hosts

echo
echo
echo

echo "::1		localhost" | tee -a /etc/hosts

echo
echo
echo

echo "127.0.1.1      arch" | tee -a /etc/hosts

echo
echo
echo

sleep 7

echo "Instalar o gestor de rede"

echo
echo
echo

pacman -S networkmanager --needed

echo
echo
echo

systemctl enable NetworkManager

echo
echo
echo

sleep 7

echo 'Descomentar a linha wheel no ficheiro /etc/sudoers'

echo
echo
echo

sleep 7

EDITOR=nano visudo

echo "Definir a palavra passe do root"

echo
echo
echo

sleep 7

passwd 

echo
echo
echo

echo "Adicionar utilizador seilaeu"

useradd -m -g users -G wheel -s /bin/bash seilaeu

echo
echo
echo

grep seilaeu /etc/passwd

echo
echo
echo

groups seilaeu

echo
echo
echo

echo "Definir a palavra passe de seilaeu"

echo
echo
echo

sleep 7

passwd seilaeu 

echo
echo
echo

echo "Instalar e configurar o carregador de arranque"

echo
echo
echo

pacman -S grub efibootmgr sbctl --needed

echo
echo
echo 

/usr/sbin/grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=Arch --modules=\"tpm\" --disable-shim-lock && echo \"\" && echo \"\" && echo -e '\e[30;43mUrgente: É necessário reassinar o ficheiro grubx64.efi com o comando \"sudo sbctl sign -s /boot/efi/EFI/arch/grubx64.efi\" \e[0m' && echo \"\"

echo
echo
echo

grub-mkconfig -o /boot/grub/grub.cfg

echo
echo
echo

sbctl status 

echo
echo
echo

sleep 7

echo
echo
echo

sbctl create-keys 

echo
echo
echo

sbctl enroll-keys -m -f 

echo
echo
echo

sbctl sign -s /boot/efi/EFI/arch/grubx64.efi
sbctl sign -s /boot/vmlinuz-linux

echo
echo
echo

sbctl list-files

echo
echo
echo
