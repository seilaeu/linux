#!/bin/bash

# Evita correr como root por causa do yay
if [ "$EUID" -eq 0 ]; then
    echo "ERRO: Executa este script como utilizador normal (não como root)."
    exit 1
fi

printf "\n=== 1/7: Verificar Mirrors (atualiza se tiverem mais de 7 dias) ===\n"
if [ ! -f /etc/pacman.d/mirrorlist ] || [ -n "$(find /etc/pacman.d/mirrorlist -mtime +7 2>/dev/null)" ]; then
    echo "A atualizar lista de mirrors..."
    sudo cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak
    if ! sudo reflector --verbose --country Portugal,Spain,France -p https --age 6 --latest 10 --sort rate --save /etc/pacman.d/mirrorlist; then
        echo "Aviso: Reflector falhou. A manter mirrors anteriores."
        sudo cp /etc/pacman.d/mirrorlist.bak /etc/pacman.d/mirrorlist
    fi
else
    echo "Mirrors atualizados recentemente (< 7 dias). A saltar."
fi

printf "\n=== 2/7: Notícias do Arch Linux ===\n"
NOTICIAS=$(yay -Pw 2>/dev/null)
if [ -n "$NOTICIAS" ]; then
    echo "$NOTICIAS"
    printf "\n"
    read -p "Existem notícias importantes acima. Pressione [Enter] para continuar..."
else
    echo "Sem notícias novas."
fi

printf "\n=== 3/7: Atualizar Sistema (Oficial + AUR) ===\n"
sudo pacman -Syu && yay -Sua

printf "\n=== 4/7: Remover Pacotes Órfãos ===\n"
ORFAOS=$(pacman -Qqtd)
if [ -n "$ORFAOS" ]; then
    sudo pacman -Rns $ORFAOS
else
    echo "Sem pacotes órfãos."
fi

printf "\n=== 5/7: Limpeza de Cache (mantém últimas 3 versões) ===\n"
sudo paccache -rk 3
sudo paccache -ruk 0
yay -Sc --aur --noconfirm

printf "\n=== 6/7: Links Simbólicos Partidos e Ficheiros .pacnew ===\n"
sudo find / \( -path '/proc' -o -path '/run' -o -path '/sys' -o -path '/tmp' -o -path '/var/tmp' -o -path "$HOME/.config/mozilla/firefox/*.default-release/lock" -o -path "$HOME/.mozilla/firefox/*.default-release/lock" \) -prune -o -xtype l -print
pacdiff -o || true

printf "\n=== 7/7: Serviços, Erros, Secure Boot e Kernel ===\n"
systemctl --failed
journalctl -p 3 -b --no-pager

if command -v sbctl &> /dev/null; then
    printf "\n--- Estado Secure Boot ---\n"
    sudo sbctl verify | grep "is signed" || echo "AVISO: Nenhum binário assinado detetado!"
fi

KERNEL_ATIVO=$(uname -r)
KERNEL_DISCO=$(pacman -Q linux | awk '{print $2}' | sed 's/\.arch/-arch/')
if [ "$KERNEL_ATIVO" != "$KERNEL_DISCO" ]; then
    printf "\n[AVISO] O kernel foi atualizado ($KERNEL_ATIVO -> $KERNEL_DISCO). Reinicia o computador quando possível.\n"
fi

printf "\nAtualização e manutenção concluídas!\n"
