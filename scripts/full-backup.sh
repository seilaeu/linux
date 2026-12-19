#!/bin/bash
# full system backup

# Backup destination
backdest=/mnt/dados/linux/backup/`cat /etc/hostname`

# Labels for backup name
type=full
date=$(date "+%F")
backupfile="$backdest/`cat /etc/hostname`-$type-backup-$date.tar.zst"

# Exclude file location
#exclude_file="/mnt/dados/linux/distribuições/$distro/documentação/exclusões.$distro"
exclude_file="/mnt/dados/linux/distribuições/`cat /etc/hostname`/documentação/exclusões.`cat /etc/hostname`"

# Check if chrooted prompt.
echo -n "First chroot from a LiveCD.  Are you ready to backup? (y/n): "
read executeback

# Check if exclude file exists
if [ ! -f $exclude_file ]; then
  echo -n "No exclude file exists, continue? (y/n): "
  read continue
  if [ $continue == "n" ]; then exit; fi
fi

if [ $executeback = "y" ]; then
  # -p, --acls and --xattrs store all permissions, ACLs and extended attributes.
  # Without both of these, many programs will stop working!
  # It is safe to remove the verbose (-v) flag. If you are using a
  # slow terminal, this can greatly speed up the backup process.
  tar --exclude-from="$exclude_file" --acls --xattrs -cpvaf "$backupfile" /
fi
