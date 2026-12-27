# Instalação Automatizada do Arch Linux

Scripts pessoais para instalação completa e limpa do **Arch Linux** (UEFI + GRUB + Secure Boot) com **KDE Plasma 6** (`plasma-login-manager`), otimizados para **AMD Ryzen 5 5655G** e motherboard **MSI A520M-A PRO** (teclado PT-PT / fuso horário Lisboa).

## Pré-requisitos na BIOS (MSI A520M-A PRO)
1. Arranque em modo **UEFI** (CSM desativado).
2. *Secure Boot*: Ir a **Settings -> Security -> Secure Boot**, definir **Secure Boot Mode** como **Custom** e limpar as chaves existentes (**Setup Mode**) antes de iniciar a instalação. 

---

## Passo a Passo da Instalação

### 1. No Ambiente Live (Pen USB)
Carregar o teclado português, instalar o `git` e clonar este repositório:

```bash
loadkeys pt-latin9
pacman -Sy --noconfirm git
git clone https://github.com/seilaeu/linux.git
cd linux
chmod +x *.sh
```

*(Nota: se ainda não tiveres criado as partições, cria-as agora com `cfdisk /dev/nvme0n1` antes de avançar).*

Executar o **Script 1** (verificação de rede, formatação e montagem das partições):
```bash
./1-preparar.sh
```

Copiar os scripts para dentro do novo sistema (para estarem acessíveis no `chroot` e após reiniciar) e executar o **Script 2** (mirrors, sistema base, `fstab` e entrada no `arch-chroot`):
```bash
cp -r ../linux /mnt/root/
./2-base.sh
```

---

### 2. Dentro do `arch-chroot`
Aceder à pasta copiada e executar o **Script 3** (utilizador, passwords, fuso horário, locale PT-PT, GRUB e chaves `sbctl`):

```bash
cd /root/linux
./3-sistema.sh
```

Copiar os scripts para a pasta do teu novo utilizador (substitui `seilaeu` se escolheste outro nome), sair do `chroot` e reiniciar:
```bash
cp -r /root/linux /home/seilaeu/
chown -R seilaeu:seilaeu /home/seilaeu/linux
exit
umount -R /mnt
reboot
```

*(Se desactivaste o Secure Boot, entra agora na BIOS e ativa o **Secure Boot**).*

---

### 3. No Sistema Instalado (Utilizador Normal)
Após iniciar sessão no terminal com o teu utilizador, executar o **Script 4** (instala `yay`, KDE Plasma 6, `plasma-login-manager`, drivers AMD/PipeWire, aplicações e firewall):

```bash
cd ~/linux
./4-pos-instalacao.sh
```

No final, reinicia para entrar no ambiente gráfico:
```bash
sudo reboot
```
