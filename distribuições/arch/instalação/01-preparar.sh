#!/bin/bash
set -e

DISCO="/dev/nvme0n1"

pausa() {
    printf "\n"
    read -r -p "Pressione [Enter] para continuar..."
}

echo "=== FASE 1 (PREPARAR): $(date) ==="

loadkeys pt-latin9

printf "\n--- Modo de Arranque ---\n"
if [ -f /sys/firmware/efi/fw_platform_size ] && [ "$(cat /sys/firmware/efi/fw_platform_size)" = "64" ]; then
    echo "Modo UEFI (64-bit) detetado."
else
    echo "Erro: Modo UEFI 64-bit não detetado. Reinicia a pen em modo UEFI antes de continuar."
    exit 1
fi
pausa

printf "\n--- Interfaces e Rede ---\n"
ip -br link
if ping -c 3 ping.archlinux.org >/dev/null 2>&1; then
    echo "Ligação à internet OK."
else
    echo "Erro: Sem ligação à internet. Verifica o cabo ou configura o Wi-Fi (iwctl) antes de continuar."
    exit 1
fi
pausa

timedatectl set-ntp true
printf "\nData/Hora: $(date)\n"
pausa

if [ ! -b "$DISCO" ]; then
    echo "Erro: O disco $DISCO não foi encontrado."
    exit 1
fi

printf "\n--- Discos e Partições Disponíveis ---\n"
lsblk -f "$DISCO"

printf "\n"
read -r -p "Queres abrir o fdisk em $DISCO para criar/editar partições? (sim/nao): " ABRIR_FDISK
if [ "$ABRIR_FDISK" = "sim" ]; then
    fdisk "$DISCO"
    partprobe "$DISCO" 2>/dev/null || true

    printf "\n--- Partições Atualizadas ---\n"
    lsblk -f "$DISCO"
fi

printf "\n"
read -r -p "Número da partição raiz em ${DISCO}p (ex: 2): " NUM_ROOT
PART_ROOT="${DISCO}p${NUM_ROOT}"

if [ -z "$NUM_ROOT" ] || [ ! -b "$PART_ROOT" ]; then
    echo "Erro: Tens de indicar um número de partição válido em $DISCO."
    exit 1
fi

read -r -p "AVISO: Todos os dados em $PART_ROOT serão apagados. Continuar? (sim/nao): " CONFIRMA_ROOT
if [ "$CONFIRMA_ROOT" != "sim" ]; then
    echo "Operação cancelada pelo utilizador."
    exit 1
fi

read -r -p "Formatar $PART_ROOT em (ext4 / btrfs): " FORMAT_ROOT
case $FORMAT_ROOT in
    ext4)
        mkfs.ext4 -F -L arch "$PART_ROOT"
        mount -t ext4 "$PART_ROOT" /mnt
        ;;
    btrfs)
        mkfs.btrfs -f -L arch "$PART_ROOT"
        mount "$PART_ROOT" /mnt
        btrfs subvolume create /mnt/@
        umount /mnt
        mount -o noatime,compress=zstd,discard=async,subvol=@ "$PART_ROOT" /mnt
        ;;
    *)
        echo "Erro: Opção '$FORMAT_ROOT' inválida. Usa apenas 'ext4' ou 'btrfs'."
        exit 1
        ;;
esac
pausa

printf "\n"
read -r -p "Número da partição EFI em ${DISCO}p (ex: 1): " NUM_EFI
PART_EFI="${DISCO}p${NUM_EFI}"

if [ -z "$NUM_EFI" ] || [ ! -b "$PART_EFI" ]; then
    echo "Erro: Tens de indicar um número de partição EFI válido em $DISCO."
    exit 1
fi

if [ "$PART_EFI" = "$PART_ROOT" ]; then
    echo "Erro: A partição EFI não pode ser a mesma que a partição raiz."
    exit 1
fi

read -r -p "Formatar $PART_EFI em FAT32? (sim/nao): " FORMAT_EFI
if [ "$FORMAT_EFI" = "sim" ]; then
    mkfs.fat -F32 -n EFI "$PART_EFI"
elif [ "$(lsblk -no FSTYPE "$PART_EFI")" != "vfat" ]; then
    echo "Erro: A partição $PART_EFI não está formatada em FAT32 (vfat)."
    exit 1
fi

mount --mkdir "$PART_EFI" /mnt/boot/efi
echo "Partição $PART_EFI montada em /mnt/boot/efi."
pausa

printf "\n--- Estado Final das Montagens ---\n"
lsblk -f "$DISCO"
