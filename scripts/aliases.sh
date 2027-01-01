alias ligações-quebradas-procurar='sudo find / -regextype posix-extended -regex "^(/dev|/mnt|/proc|/run|/sys|/tmp|/var/tmp|$HOME/\.config/mozilla/firefox/[^/]+\.default-release/lock|$HOME/\.mozilla/firefox/[^/]+\.default-release/lock)$" -prune -o -xtype l -print && echo'

alias ligações-quebradas-remover='sudo find / -regextype posix-extended -regex "^(/dev|/mnt|/proc|/run|/sys|/tmp|/var/tmp|$HOME/\.config/mozilla/firefox/[^/]+\.default-release/lock|$HOME/\.mozilla/firefox/[^/]+\.default-release/lock)$" -prune -o -xtype l -print -exec rm -vf {} + && echo'

alias directorias-tamanho-crescente="du -h --max-depth=1 | sort -h"
alias directorias-tamanho-decrescente="du -h --max-depth=1 | sort -rh"

alias ficheiros-tamanho-crescente='find . -maxdepth 1 -type f -exec du -h {} + | sort -h'
alias ficheiros-tamanho-decrescente='find . -maxdepth 1 -type f -exec du -h {} + | sort -rh'

alias mega-directorias='find /mnt/dados -regextype posix-extended -regex "^/mnt/dados/(backup|teste|filmes|música)$" -prune -o -type d -print | wc -l'
alias mega-ficheiros='find /mnt/dados -regextype posix-extended -regex "^/mnt/dados/(\.megaignore|backup|filmes|música|teste|dados-spideroak.zip)$" -prune -o -type f -print | wc -l'
alias gdrive-ficheiros="find /mnt/dados/pessoal/ -type f -print | wc -l"

alias sair="dbus-send --session --type=method_call --dest=org.kde.Shutdown /Shutdown org.kde.Shutdown.logout"
alias desligar="systemctl poweroff"
alias reiniciar="systemctl reboot"
