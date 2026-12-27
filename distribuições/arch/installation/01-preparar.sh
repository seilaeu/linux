#!/bin/bash
set -e

loadkeys pt-latin9

printf "\n--- Modo de Arranque (64 = UEFI) ---\n"
cat /sys/firmware/efi/fw_platform_size

printf "\n--- Interfaces e Rede ---\n"
ip -br link
ping -c 3 ping.archlinux.org

timedatectl set-ntp true
printf "\nData/Hora: $(date)\n"

printf "\n--- Partições Disponíveis ---\n"
lsblk -f

printf "\n"
read -p "Indica a partição RAIZ (ex: nvme0n1p2) ou Enter para saltar: " PART_ROOT
if [ -n "$PART_ROOT" ]; then
    read -p "Formatar /dev/$PART_ROOT em (ext4 / btrfs / nao): " FORMAT_ROOT
    case $FORMAT_ROOT in
        ext4)
            mkfs.ext4 -F -L arch "/dev/$PART_ROOT"
            mount "/dev/$PART_ROOT" /mnt
            ;;
        btrfs)
            mkfs.btrfs -f -L arch "/dev/$PART_ROOT"
            mount "/dev/$PART_ROOT" /mnt
            btrfs subvolume create /mnt/@
            umount -l /mnt
            mount -o noatime,space_cache=v2,compress=zstd,ssd,discard=async,subvol=@ "/dev/$PART_ROOT" /mnt
            ;;
    esac
fi

printf "\n"
read -p "Indica a partição EFI (ex: nvme0n1p1) ou Enter para saltar: " PART_EFI
if [ -n "$PART_EFI" ]; then
    read -p "Formatar /dev/$PART_EFI em FAT32? (sim/nao): " FORMAT_EFI
    [ "$FORMAT_EFI" = "sim" ] && mkfs.fat -F32 -n EFI "/dev/$PART_EFI"

    read -p "Montar /dev/$PART_EFI em /mnt/boot/efi? (sim/nao): " MOUNT_EFI
    [ "$MOUNT_EFI" = "sim" ] && mount --mkdir "/dev/$PART_EFI" /mnt/boot/efi
fi

printf "\n--- Estado Final das Montagens ---\n"
lsblk -f
