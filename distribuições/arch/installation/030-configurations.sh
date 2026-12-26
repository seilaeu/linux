#!/bin/bash

# Garantir que todas as variáveis sensíveis são apagadas ao sair ou interromper (Ctrl+C)
trap 'unset PASS_ROOT PASS_USER PASS_ROOT_CONFIRM PASS_USER_CONFIRM' EXIT

# --- PEDIR DADOS NO INÍCIO (SEGURO PARA GITHUB) ---

# 1. Escolher o nome de utilizador (padrão: seilaeu)
read -p "Nome do novo utilizador [padrão: seilaeu]: " INPUT_USER
UTILIZADOR=${INPUT_USER:-seilaeu}

# 2. Pedir e confirmar palavra-passe do ROOT
while true; do
    echo -n "Define a palavra-passe para o ROOT: "
    read -s PASS_ROOT
    echo ""
    echo -n "Confirma a palavra-passe para o ROOT: "
    read -s PASS_ROOT_CONFIRM
    echo ""

    if [ -n "$PASS_ROOT" ] && [ "$PASS_ROOT" = "$PASS_ROOT_CONFIRM" ]; then
        break
    else
        echo "As palavras-passe não coincidem ou estão vazias. Tenta novamente."
    fi
done

# 3. Pedir e confirmar palavra-passe do UTILIZADOR
while true; do
    echo -n "Define a palavra-passe para $UTILIZADOR: "
    read -s PASS_USER
    echo ""
    echo -n "Confirma a palavra-passe para $UTILIZADOR: "
    read -s PASS_USER_CONFIRM
    echo ""

    if [ -n "$PASS_USER" ] && [ "$PASS_USER" = "$PASS_USER_CONFIRM" ]; then
        break
    else
        echo "As palavras-passe não coincidem ou estão vazias. Tenta novamente."
    fi
done

unset PASS_ROOT_CONFIRM PASS_USER_CONFIRM
echo -e "\nDados registados! A iniciar a instalação automática...\n"
# --------------------------------------------------

echo -e "\n\n\nDefinir o fuso horário para Lisboa..."
ln -sfv /usr/share/zoneinfo/Europe/Lisbon /etc/localtime
hwclock --systohc
sleep 3

echo -e "\n\n\nConfigurar Localização..."
echo "pt_PT.UTF-8 UTF-8" | tee /etc/locale.gen
locale-gen
sleep 3

echo -e "\n\n\nDefinir idioma..."
echo "LANG=pt_PT.UTF-8" | tee /etc/locale.conf
sleep 3

echo -e "\n\n\nDefinir o tipo de letra e teclado no terminal..."
cat <<EOF > /etc/vconsole.conf
KEYMAP=pt-latin9
FONT=lat1-16
FONT_MAP=8859-1
EOF
sleep 3

echo -e "\n\n\nConfiguração da rede..."
echo "arch" | tee /etc/hostname
cat <<EOF > /etc/hosts
127.0.0.1   localhost
::1         localhost
127.0.1.1   arch.localdomain arch
EOF
sleep 3

echo -e "\n\n\nInstalar e ativar o gestor de rede..."
pacman -S networkmanager --needed --noconfirm
systemctl enable NetworkManager
sleep 3

echo -e "\n\n\nDescomentar a linha %wheel no ficheiro /etc/sudoers..."
sed -i 's/^# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers
visudo -c
sleep 3

echo -e "\n\n\nDefinir a palavra-passe do root..."
echo "root:$PASS_ROOT" | chpasswd
sleep 2

echo -e "\n\n\nAdicionar utilizador $UTILIZADOR e definir palavra-passe..."
useradd -m -U -G wheel -s /bin/bash "$UTILIZADOR"
echo "$UTILIZADOR:$PASS_USER" | chpasswd
grep "$UTILIZADOR" /etc/passwd
groups "$UTILIZADOR"
sleep 3

# Limpar as variáveis sensíveis da memória assim que aplicadas
unset PASS_ROOT PASS_USER

echo -e "\n\n\nVerificar ambiente UEFI e instalar GRUB + sbctl..."
if [ ! -f /sys/firmware/efi/fw_platform_size ]; then
    echo "ERRO: O sistema não arrancou em modo UEFI! A abortar configuração do bootloader."
    exit 1
fi

echo "Modo UEFI confirmado ($(cat /sys/firmware/efi/fw_platform_size)-bit)."
mount -t efivarfs efivarfs /sys/firmware/efi/efivars 2>/dev/null || true

pacman -S grub efibootmgr sbctl --needed --noconfirm

grub-install --target=x86_64-efi --efi-directory=/boot/efi --boot-directory=/boot --bootloader-id=Arch --modules="tpm" --disable-shim-lock
grub-mkconfig -o /boot/grub/grub.cfg

echo -e "\n\n\nConfigurar Secure Boot com sbctl..."
sbctl status
sleep 3

sbctl create-keys
sbctl enroll-keys -m -f

sbctl sign -s /boot/efi/EFI/Arch/grubx64.efi
sbctl sign -s /boot/vmlinuz-linux

sbctl sign-all
sbctl list-files
sleep 5

echo -e "\n\n\nConfiguração concluída com sucesso para o utilizador $UTILIZADOR!"
