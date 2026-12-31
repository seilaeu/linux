# Instalação Automatizada do Arch Linux

Scripts pessoais para instalação completa e limpa do **Arch Linux** (UEFI + GRUB + Secure Boot) com **KDE Plasma 6** (`plasma-login-manager`), otimizados para **AMD Ryzen 5 5655G** e motherboard **MSI A520M-A PRO** (teclado PT-PT / fuso horário Lisboa).

## Pré-requisitos na BIOS (MSI A520M-A PRO)
1. Arranque em modo **UEFI** (CSM desativado).
2. *Secure Boot*: Ir a **Settings -> Security -> Secure Boot**, definir **Secure Boot Mode** como **Custom** e limpar as chaves existentes (**Setup Mode**) antes de iniciar a instalação.

---

## Estrutura dos Scripts
* **`00-instalar.sh`**: Script mestre que valida os ficheiros, inicia o registo (*log*), executa as fases 1 e 2, guarda o *log* no novo sistema, limpa os scripts temporários e desmonta `/mnt` automaticamente.
* **`01-preparar.sh`**: Validação de modo UEFI e rede, particionamento opcional (`fdisk`), formatação (`ext4` ou `btrfs` com subvolume `@`) e montagem das partições (`/mnt` e `/mnt/boot/efi`).
* **`02-base.sh`**: Otimização de *mirrors* (`reflector`), instalação do sistema base (`pacstrap`), geração e revisão do `fstab`, cópia dos scripts seguintes para `/mnt/root` e entrada automática no `arch-chroot`.
* **`03-sistema.sh`**: Configuração de utilizador (padrão: `seilaeu`), palavras-passe, fuso horário, *locale* PT-PT, ZRAM, `sudo`, GRUB, configuração opcional do Secure Boot (`sbctl`) e movimentação do `04-desktop.sh` para a pasta pessoal do utilizador criado.
* **`04-desktop.sh`**: Instalação do `yay` (AUR), KDE Plasma 6, `plasma-login-manager`, aceleração gráfica AMD (Radeon Vega) e áudio (PipeWire), aplicações, TRIM semanal (`fstrim.timer`) e firewall (`ufw`).

> **Registo de Instalação (Log):** Todas as etapas da instalação (desde o ambiente Live até à conclusão do ambiente gráfico) ficam registadas automaticamente em **`/var/log/arch-install.log`** para facilitar o diagnóstico caso ocorra algum erro.

---

## Passo a Passo da Instalação

### 1. No Ambiente Live (Pen USB)
Carregar o teclado português, instalar o `git`, clonar o repositório e iniciar o **Script Mestre**:

```bash
loadkeys pt-latin9
pacman -Sy --noconfirm git
git clone https://github.com/seilaeu/linux
cd linux
chmod +x *.sh
./00-instalar.sh
```

> **Nota:** O `00-instalar.sh` executa automaticamente o `01-preparar.sh` (onde podes abrir o `fdisk` se ainda não tiveres criado as partições) e o `02-base.sh`, entrando no `arch-chroot` para correr o `03-sistema.sh`.

---

### 2. Conclusão da Fase Live / Chroot
O `03-sistema.sh` corre automaticamente dentro do `arch-chroot` e prepara o `04-desktop.sh` na pasta pessoal do utilizador configurado (ex: `/home/seilaeu`). 

Assim que terminar, sai automaticamente do `chroot`, e o `00-instalar.sh` guarda o registo, limpa os ficheiros temporários e **desmonta as partições automaticamente**. Basta reiniciar:

```bash
reboot
```

*(Se configuraste as chaves do Secure Boot na Fase 3, entra agora na BIOS e ativa o **Secure Boot** antes de arrancar no novo sistema).*

---

### 3. No Sistema Instalado (Utilizador Normal)
Após iniciar sessão no terminal com o teu utilizador, executa o **Script 4** (que já se encontra na tua pasta pessoal):

```bash
./04-desktop.sh
```

No final, podes consultar o registo completo em `/var/log/arch-install.log`, remover o script de instalação (opcional) e reiniciar para entrar no ambiente gráfico:

```bash
rm -f ~/04-desktop.sh
sudo reboot
```
