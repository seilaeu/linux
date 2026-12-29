#!/bin/bash
set -e

pausa() {
    printf "\n"
    read -r -p "Pressione [Enter] para continuar..."
}

definir_password() {
    local conta="$1"
    local p1 p2
    while true; do
        read -r -s -p "Define a palavra-passe para $conta: " p1; echo
        read -r -s -p "Confirma a palavra-passe para $conta: " p2; echo
        if [ -n "$p1" ] && [ "$p1" = "$p2" ]; then
            printf '%s:%s\n' "$conta" "$p1" | chpasswd
            break
        fi
        echo "As palavras-passe não coincidem ou estão vazias."
    done
}

# Fase 3A: Leitura de utilizador e palavras-passe (fora do registo por segurança)
if [ -z "$ARCH_CHROOT_LOGGED" ]; then
    read -r -p "Nome do novo utilizador [padrão: seilaeu]: " INPUT_USER
    UTILIZADOR=${INPUT_USER:-seilaeu}

    printf "\n--- A configurar Sudo e Utilizadores ---\n"
    echo "%wheel ALL=(ALL:ALL) ALL" > /etc/sudoers.d/wheel
    chmod 440 /etc/sudoers.d/wheel
    visudo -c

    definir_password "root"

    if ! id "$UTILIZADOR" &>/dev/null; then
        useradd -m -U -G wheel -s /bin/bash "$UTILIZADOR"
    fi
    definir_password "$UTILIZADOR"

    mkdir -p /var/log
    echo "=== FASE 3 (CHROOT - UTILIZADOR: $UTILIZADOR): $(date) ===" >> /var/log/arch-install.log

    export ARCH_CHROOT_LOGGED=1
    export UTILIZADOR
    exec script -q -f -a -c "$(printf '%q' "$0")" /var/log/arch-install.log
fi

# Fase 3B: Restante configuração (com registo em pseudo-terminal)
printf "\n--- A configurar Fuso Horário, Locale e Teclado ---\n"
ln -sfv /usr/share/zoneinfo/Europe/Lisbon /etc/localtime
hwclock --systohc

echo "pt_PT.UTF-8 UTF-8" > /etc/locale.gen
locale-gen
echo "LANG=pt_PT.UTF-8" > /etc/locale.conf

cat <<EOF > /etc/vconsole.conf
KEYMAP=pt-latin9
FONT=lat1-16
FONT_MAP=8859-1
EOF

echo "arch" > /etc/hostname
cat <<EOF > /etc/hosts
127.0.0.1   localhost
::1         localhost
127.0.1.1   arch
EOF
pausa

printf "\n--- A atualizar sistema, instalar e ativar NetworkManager e configurar ZRAM ---\n"
pacman -Syu networkmanager zram-generator --needed
systemctl enable NetworkManager

cat <<EOF > /etc/systemd/zram-generator.conf
[zram0]
zram-size = min(ram / 2, 8192)
compression-algorithm = zstd
swap-priority = 100
EOF
pausa

if [ ! -f /sys/firmware/efi/fw_platform_size ]; then
    echo "ERRO: O sistema não arrancou em modo UEFI!"
    exit 1
fi

printf "\n--- A instalar e configurar GRUB ---\n"
mount -t efivarfs efivarfs /sys/firmware/efi/efivars 2>/dev/null || true
pacman -S grub efibootmgr sbctl --needed

# Desativa o zswap para evitar conflitos com o zram
if ! grep -q "zswap.enabled=0" /etc/default/grub; then
    sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="\([^"]*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 zswap.enabled=0"/' /etc/default/grub
fi

if ! grep -q "GRUB_EARLY_INITRD_LINUX_STOCK" /etc/default/grub; then
    printf '\nGRUB_EARLY_INITRD_LINUX_STOCK=""\n' >> /etc/default/grub
fi

grub-install --target=x86_64-efi --efi-directory=/boot/efi --boot-directory=/boot --bootloader-id=Arch --modules="tpm" --disable-shim-lock
grub-mkconfig -o /boot/grub/grub.cfg
pausa

printf "\n--- Configuração do Secure Boot (sbctl) ---\n"
read -r -p "Queres configurar e assinar o Secure Boot agora? (sim/nao): " CONFIG_SB
if [ "$CONFIG_SB" = "sim" ]; then
    sbctl status || true
    if [ ! -d /var/lib/sbctl/keys ]; then
        sbctl create-keys || true
    fi
    sbctl enroll-keys -m -f || echo "AVISO: Não foi possível registar chaves (verifica se a BIOS está em Setup Mode)."
    sbctl sign -s /boot/efi/EFI/Arch/grubx64.efi || true
    sbctl sign -s /boot/vmlinuz-linux || true
    sbctl sign-all || true

    printf "\n--- Verificação das assinaturas Secure Boot ---\n"
    sbctl list-files || true
    sbctl verify | grep "is signed" || true
    pausa
else
    echo "Configuração do Secure Boot ignorada pelo utilizador."
fi

printf "\n--- A preparar script pós-instalação para $UTILIZADOR ---\n"
if [ -f /root/04-desktop.sh ]; then
    cp /root/04-desktop.sh "/home/$UTILIZADOR/"
    chown "$UTILIZADOR:$UTILIZADOR" "/home/$UTILIZADOR/04-desktop.sh"
    chmod +x "/home/$UTILIZADOR/04-desktop.sh"
    echo "04-desktop.sh copiado para /home/$UTILIZADOR/."
fi

printf "\nConfiguração do chroot concluída para $UTILIZADOR! A regressar ao ambiente Live...\n"
