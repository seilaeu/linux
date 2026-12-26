#!/bin/bash

echo && sudo reflector --verbose --country Portugal,Spain,France -p https --age 6 --latest 10 --sort rate --save /etc/pacman.d/mirrorlist && \
yay -Pw && \
sudo pacman -Syu && \
yay -Sua && echo && \
( [[ -z $(pacman -Qqtd) ]] || sudo pacman -Rns $(pacman -Qqtd) ) && echo && \
sudo paccache -rk 3 && sudo paccache -ruk 0 && yay -Sc --noconfirm && echo && \
sudo find / \( -path '/proc' -o -path '/run' -o -path '/sys' -o -path '/home/seilaeu/.config/mozilla/firefox/*.default-release/lock' \) -prune -o -xtype l -print && echo && \
pacdiff -o && echo && \
systemctl --failed && echo && \
journalctl -p 3 -b && echo && \
echo "Atualização e manutenção concluídas."
