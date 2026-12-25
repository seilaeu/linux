#!/bin/bash

sudo dnf upgrade && echo
sudo dnf autoremove && echo
sudo dnf clean all && echo
sudo find / \( -path '/proc' -o -path '/run' -o -path '/sys' -o -path '/home/seilaeu/.config/mozilla/firefox/*.default-release/lock' \) -prune -o -xtype l -print && echo
systemctl --failed && echo && journalctl -p 3 -b && echo
