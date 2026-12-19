#!/bin/bash

sudo apt-get update && echo
sudo apt-get upgrade && echo
sudo apt-get dist-upgrade && echo
sudo apt-get autoremove && echo
sudo apt-get clean all && echo
sudo find / -not -path '/proc*' -not -path '/run*' -xtype l && echo
systemctl --failed && echo
journalctl -p 3 -b && echo
echo "                                Sistema actualizado!"
