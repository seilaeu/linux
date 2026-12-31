#!/bin/bash
set -e

pausa() {
    printf "\n"
    read -r -p "Pressione [Enter] para continuar..."
}

# Evitar correr diretamente como root
if [ "$EUID" -eq 0 ]; then
    echo "ERRO: Executa este script como o teu utilizador normal (não como root)."
    exit 1
fi

# Ativar registo em pseudo-terminal (sem depender de variáveis de ambiente no sudo)
if [ "$1" != "--logged" ]; then
    LOG_FILE="/var/log/arch-install.log"
    sudo touch "$LOG_FILE"
    sudo chown "$USER:$USER" "$LOG_FILE"
    echo "=== FASE 4 (DESKTOP): $(date) ===" >> "$LOG_FILE"
    SCRIPT_PATH="$(readlink -f "$0")"
    exec script -e -q -f -a -c "$(printf '%q' "$SCRIPT_PATH") --logged" "$LOG_FILE"
fi

# Manter a sessão sudo ativa durante todo o script
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

printf "\n=== 1/6: Ferramentas de Compilação e YAY (AUR) ===\n"
sudo pacman -Syu base-devel git --needed

if ! command -v yay &> /dev/null; then
    rm -rf /tmp/yay
    git clone https://aur.archlinux.org/yay.git /tmp/yay
    (
        cd /tmp/yay
        makepkg -rsi
    )
    rm -rf /tmp/yay
fi
pausa

printf "\n=== 2/6: Ambiente Gráfico KDE Plasma 6 e Plasma Login Manager ===\n"
sudo pacman -S plasma-desktop plasma-login-manager konsole kate dolphin ark kcalc okular gwenview \
plasma-pa kwalletmanager kwallet-pam ktorrent elisa breeze-gtk kde-gtk-config kmymoney \
plasma-systemmonitor kdeplasma-addons kalarm kinfocenter kompare kamoso plasma-nm \
libappindicator-gtk3 audiocd-kio plasma-browser-integration kscreen --needed

# Garantir teclado PT-PT no plasma-login-manager
sudo localectl set-x11-keymap pt pc105
sudo systemctl enable plasmalogin.service
pausa

printf "\n=== 3/6: Aceleração Gráfica AMD (Radeon Vega) e Áudio (PipeWire) ===\n"
sudo pacman -S mesa vulkan-radeon libva-utils mesa-utils vulkan-tools ffmpeg \
pipewire wireplumber pipewire-pulse pulsemixer --needed

# --global ativa os serviços de utilizador mesmo sem sessão gráfica/DBus ativa
sudo systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service
pausa

printf "\n=== 4/6: Multimédia, Escritório e Tipos de Letra ===\n"
sudo pacman -S vlc vlc-plugin-srt vlc-plugin-freetype gst-plugins-good gst-plugins-bad gst-plugins-ugly \
libreoffice-fresh libreoffice-fresh-pt unzip unrar ttf-bitstream-vera ttf-dejavu --needed

yay -S hunspell-pt_pt ttf-ms-fonts --needed
pausa

printf "\n=== 5/6: Navegadores, VPN e Downloads ===\n"
sudo pacman -S firefox firefox-i18n-pt-pt wget proton-vpn-gtk-app yt-dlp --needed
yay -S google-chrome --needed
pausa

printf "\n=== 6/6: Utilitários, Sistema e Firewall ===\n"
sudo pacman -S bash-completion ncdu usbutils tree man-db reflector rsync plocate smartmontools \
sbsigntools dosfstools ntfs-3g gdisk bind pacman-contrib pkgfile pkgstats whois fwupd ufw --needed

# Configurar plocate (comentar tudo exceto PRUNEFS) e ativar atualização automática
sudo sed -i '/^PRUNEFS/!s/^/#/' /etc/updatedb.conf
sudo updatedb || true

# Ativar TRIM semanal automático para o SSD NVMe
sudo systemctl enable --now fstrim.timer

# Ativar firewall UFW
sudo systemctl enable --now ufw.service
sudo ufw --force enable
sudo ufw status verbose

# Atualizar base de dados do pkgfile e ativar timer semanal
sudo systemctl enable --now pkgfile-update.timer
sudo pkgfile -u || echo "Aviso: Não foi possível atualizar o pkgfile agora (será atualizado pelo timer)."
pausa

# Devolver posse do ficheiro de log ao root
sudo chown root:root /var/log/arch-install.log

printf "\n======================================================\n"
printf "Instalação concluída! Log guardado em /var/log/arch-install.log\n"
printf "Podes reiniciar com: sudo reboot\n"
printf "======================================================\n"
