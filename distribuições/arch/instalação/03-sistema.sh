#!/bin/bash
set -e

trap 'unset PASS_ROOT PASS_USER PASS_ROOT_CONFIRM PASS_USER_CONFIRM' EXIT

pausa() {
    printf "\n"
    read -p "Pressione [Enter] para continuar..."
}

# Fase 3A: Leitura de utilizador e palavras-passe (fora do registo por segurança)
if [ -z "$ARCH_CHROOT_LOGGED" ]; then
    read -p "Nome do novo utilizador [padrão: seilaeu]: " INPUT_USER
    UTILIZADOR=${INPUT_USER:-seilaeu}

    while true; do
        echo -n "Define a palavra-passe para o ROOT: "
        read -s PASS_ROOT; echo ""
        echo -n "Confirma a palavra-passe para o ROOT: "
        read -s PASS_ROOT_CONFIRM; echo ""
        [ -n "$PASS_ROOT" ] && [ "$PASS_ROOT" = "$PASS_ROOT_CONFIRM" ] && break
        echo "As palavras-passe não coincidem ou estão vazias."
    done

    while true; do
        echo -n "Define a palavra-passe para $UTILIZADOR: "
        read -s PASS_USER; echo ""
        echo -n "Confirma a palavra-passe para $UTILIZADOR: "
        read -s PASS_USER_CONFIRM; echo ""
        [ -n "$PASS_USER" ] && [ "$PASS_USER" = "$PASS_USER_CONFIRM" ] && break
        echo "As palavras-passe não coincidem ou estão vazias."
    done

    unset PASS_ROOT_CONFIRM PASS_USER_CONFIRM

    printf "\n--- A configurar Sudo e Utilizadores ---\n"
    echo "%wheel ALL=(ALL:ALL) ALL" > /etc/sudoers.d/wheel
    chmod 440 /etc/sudoers.d/wheel
    visudo -c

    printf '%s:%s\n' "root" "$PASS_ROOT" | chpasswd
    if ! id "$UTILIZADOR" &>/dev/null; then
        useradd -m -U -G wheel -s /bin/bash "$UTILIZADOR"
    fi
    printf '%s:%s\n' "$UTILIZADOR" "$PASS_USER" | chpasswd
    unset PASS_ROOT PASS_USER

    mkdir -p /var/log
    echo "=== FASE 3 (CHROOT - UTILIZADOR: $UTILIZADOR): $(date) ===" >> /var/log/arch-install.log

    export ARCH_CHROOT_LOGGED=1
    export UTILIZADOR
    exec script -q -f -a -c "$0" /var/log/arch-install.log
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
read -p "Queres configurar e assinar o Secure Boot agora? (sim/nao): " CONFIG_SB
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
    sbctl verify || true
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

printf "\nConfiguração concluída para $UTILIZADOR! Podes sair do chroot (exit) e reiniciar.\n"
