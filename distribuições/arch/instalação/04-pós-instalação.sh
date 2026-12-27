#!/bin/bash
set -e

pausa() {
    printf "\n"
    read -p "Pressione [Enter] para continuar..."
}

# Evitar correr como root (o makepkg e o yay exigem utilizador normal)
if [ "$EUID" -eq 0 ]; then
    echo "ERRO: Executa este script como o teu utilizador normal (não como root)."
    exit 1
fi

printf "\n=== 1/6: Ferramentas de Compilação e YAY (AUR) ===\n"
sudo pacman -S base-devel git --needed 

if ! command -v yay &> /dev/null; then
    cd /tmp
    rm -rf yay
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -rsi 
    cd ~
    rm -rf /tmp/yay
fi
pausa

printf "\n=== 2/6: Ambiente Gráfico KDE Plasma 6 e Plasma Login Manager ===\n"
sudo pacman -S plasma-desktop plasma-login-manager konsole kate dolphin ark kcalc okular gwenview \
plasma-pa kwalletmanager kwallet-pam ktorrent elisa breeze-gtk kde-gtk-config kmymoney \
plasma-systemmonitor kdeplasma-addons kalarm kinfocenter kompare kamoso plasma-nm \
libappindicator-gtk3 audiocd-kio plasma-browser-integration kscreen --needed

# Garantir teclado PT-PT no plasma-login-manager
sudo localectl set-x11-keymap pt
sudo systemctl enable plasmalogin.service
pausa

printf "\n=== 3/6: Aceleração Gráfica AMD (Radeon Vega) e Áudio (PipeWire) ===\n"
sudo pacman -S mesa vulkan-radeon libva-utils mesa-utils vulkan-tools \
pipewire wireplumber pipewire-pulse pulsemixer --needed

systemctl --user enable pipewire pipewire-pulse wireplumber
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
sudo pacman -S bash-completion ncdu usbutils tree man-db reflector rsync plocate \
dosfstools ntfs-3g gdisk bind pacman-contrib pkgfile pkgstats whois fwupd ufw --needed

# Configurar plocate (comentar tudo exceto PRUNEFS) e atualizar base de dados
sudo sed -i '/^PRUNEFS/!s/^/#/' /etc/updatedb.conf
sudo updatedb

# Ativar TRIM semanal automático para o SSD NVMe (ext4)
sudo systemctl enable --now fstrim.timer

# Ativar firewall UFW
sudo systemctl enable --now ufw.service
sudo ufw enable
sudo ufw status verbose

# Atualizar base de dados do pkgfile
sudo pkgfile -u
pausa

printf "\n======================================================\n"
printf "Instalação concluída! Podes reiniciar com: sudo reboot\n"
printf "======================================================\n"
