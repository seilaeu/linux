#!/bin/bash

pausa() {
    printf "\n"
    read -r -p "Pressione [Enter] para continuar..."
}

# Evita correr como root por causa do yay
if [ "$EUID" -eq 0 ]; then
    echo "ERRO: Executa este script como utilizador normal (não como root)."
    exit 1
fi

printf "\n=== 1/7: Verificar Mirrors (atualiza se tiverem mais de 7 dias) ===\n"
if [ ! -f /etc/pacman.d/mirrorlist ] || [ -n "$(find /etc/pacman.d/mirrorlist -mtime +7 2>/dev/null)" ]; then
    echo "A atualizar lista de mirrors..."
    sudo cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak
    if ! sudo reflector --verbose --country Portugal,Spain,France -p https --age 12 --latest 10 --sort rate --save /etc/pacman.d/mirrorlist; then
        echo "Aviso: Reflector falhou. A manter mirrors anteriores."
        sudo cp /etc/pacman.d/mirrorlist.bak /etc/pacman.d/mirrorlist
    fi
else
    echo "Mirrors atualizados recentemente (< 7 dias). A saltar."
fi

pausa

printf "\n=== 2/7: Notícias do Arch Linux ===\n"
NOTICIAS=$(yay -Pw 2>/dev/null)
if [ -n "$NOTICIAS" ]; then
    echo "$NOTICIAS"
    printf "\n"
    read -r -p "Existem notícias importantes acima. Pressione [Enter] para continuar..."
else
    echo "Sem notícias novas."
fi

pausa

printf "\n=== 3/7: Atualizar Sistema (Oficial + AUR) ===\n"
if ! sudo pacman -Syu; then
    echo "[ERRO] A atualização do pacman falhou. A abortar para segurança do sistema."
    exit 1
fi
yay -Sua

pausa

printf "\n=== 4/7: Remover Pacotes Órfãos ===\n"
if [ -n "$(pacman -Qqtd)" ]; then
    while mapfile -t ORFAOS < <(pacman -Qqtd) && [ ${#ORFAOS[@]} -gt 0 ]; do
        sudo pacman -Rns "${ORFAOS[@]}"
    done
else
    echo "Sem pacotes órfãos."
fi

pausa

printf "\n=== 5/7: Limpeza de Cache (mantém últimas 3 versões) ===\n"
sudo paccache -rk 3
sudo paccache -ruk 0
yay -Sc --aur --noconfirm

pausa

printf "\n=== 6/7: Links Simbólicos Partidos e Ficheiros .pacnew ===\n"
sudo find / \( -path '/dev' -o -path '/mnt' -o -path '/proc' -o -path '/run' -o -path '/sys' -o -path '/tmp' -o -path '/var/tmp' -o -path "$HOME/.config/mozilla/firefox/*.default-release/lock" -o -path "$HOME/.mozilla/firefox/*.default-release/lock" \) -prune -o -xtype l -print
pacdiff -o || true

pausa

printf "\n=== 7/7: Serviços, Erros, Saúde SMART, Secure Boot e Kernel ===\n"
systemctl --failed
journalctl -p 3 -b --no-pager

printf "\n--- Estado de Saúde SMART ---\n"
if command -v smartctl &> /dev/null; then
    for disco in /dev/nvme0n1 /dev/sda; do
        if [ -b "$disco" ]; then
            echo "Disco: $disco"
            sudo smartctl -H -A "$disco" | grep -E "SMART overall-health|Critical Warning|Temperature:|Temperature_Celsius|Percentage Used:|Wear_Leveling_Count|Media_Wearout_Indicator|Reallocated_Sector_Ct|Data Units Written:" || true
            echo ""
        fi
    done
else
    echo "Nota: Instala 'smartmontools' (sudo pacman -S smartmontools) para ver a saúde dos discos."
fi

if command -v sbctl &> /dev/null && [ -d /var/lib/sbctl/keys ]; then
    printf "\n--- Estado Secure Boot ---\n"
    FICHEIROS_SB=("/boot/efi/EFI/Arch/grubx64.efi" "/boot/vmlinuz-linux")

    for ficheiro in "${FICHEIROS_SB[@]}"; do
        if [ ! -f "$ficheiro" ]; then
            echo "[ERRO] Ficheiro não encontrado: $ficheiro"
        elif sudo sbctl verify "$ficheiro" 2>&1 | grep -q "is signed"; then
            echo "[OK] Assinado: $ficheiro"
        else
            echo "[AVISO CRÍTICO] Ficheiro não assinado: $ficheiro — Corre 'sudo sbctl sign -s $ficheiro' antes de reiniciar!"
        fi
    done
fi

KERNEL_ATIVO=$(uname -r)
if [ ! -d "/usr/lib/modules/$KERNEL_ATIVO" ]; then
    KERNEL_DISCO=$(pacman -Q linux | awk '{print $2}')
    printf "\n[AVISO] O kernel foi atualizado (%s -> %s). Reinicia o computador quando possível.\n" "$KERNEL_ATIVO" "$KERNEL_DISCO"
fi

printf "\nAtualização e manutenção concluídas!\n"
