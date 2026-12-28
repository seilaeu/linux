# Instalação Automatizada do Arch Linux

Scripts pessoais para instalação completa e limpa do **Arch Linux** (UEFI + GRUB + Secure Boot) com **KDE Plasma 6** (`plasma-login-manager`), otimizados para **AMD Ryzen 5 5655G** e motherboard **MSI A520M-A PRO** (teclado PT-PT / fuso horário Lisboa).

## Pré-requisitos na BIOS (MSI A520M-A PRO)
1. Arranque em modo **UEFI** (CSM desativado).
2. *Secure Boot*: Ir a **Settings -> Security -> Secure Boot**, definir **Secure Boot Mode** como **Custom** e limpar as chaves existentes (**Setup Mode**) antes de iniciar a instalação.

---

## Estrutura dos Scripts
* **`00-instalar.sh`**: Script mestre que valida os ficheiros, inicia o registo (*log*), executa as fases 1 e 2 e limpa os ficheiros temporários no final.
* **`01-preparar.sh`**: Verificação de rede, particionamento opcional (`fdisk`), formatação (`ext4` ou `btrfs`) e montagem das partições.
* **`02-base.sh`**: Otimização de *mirrors* (`reflector`), instalação do sistema base (`pacstrap`), geração do `fstab`, cópia dos scripts e do *log* para `/mnt` e entrada no `arch-chroot`.
* **`03-sistema.sh`**: Configuração de utilizador, palavras-passe, fuso horário, *locale* PT-PT, ZRAM, `sudo`, GRUB, chaves `sbctl` e cópia do script pós-instalação para `/home`.
* **`04-desktop.sh`**: Instalação do `yay`, KDE Plasma 6, `plasma-login-manager`, aceleração gráfica AMD/PipeWire, aplicações e firewall (`ufw`).

> **Registo de Instalação (Log):** Todas as etapas da instalação (desde o ambiente Live até à conclusão do ambiente gráfico) ficam registadas automaticamente em **`/var/log/arch-install.log`** (sem incluir palavras-passe) para facilitar o diagnóstico caso ocorra algum erro.

---

## Passo a Passo da Instalação

### 1. No Ambiente Live (Pen USB)
Carregar o teclado português, instalar o `git`, clonar o repositório e iniciar o **Script Mestre**:

```bash
loadkeys pt-latin9
pacman -Sy --noconfirm git
git clone https://github.com
cd linux
chmod +x *.sh
./00-instalar.sh
```

> **Nota:** O `00-instalar.sh` executa automaticamente o `01-preparar.sh` (onde podes abrir o `fdisk` se ainda não tiveres criado as partições) e o `02-base.sh`, copiando os scripts seguintes para `/mnt/root` e entrando no `arch-chroot`.

---

### 2. Dentro do `arch-chroot`
Já na pasta `/root`, basta executar o **Script 3**:

```bash
./03-sistema.sh
```

O script prepara automaticamente o `04-desktop.sh` na pasta pessoal do novo utilizador (`/home/<utilizador>`). Quando terminar, sai do `chroot`:

```bash
exit
```

Ao saíres do `chroot`, o `00-instalar.sh` finaliza o registo e limpa automaticamente os scripts temporários de `/mnt/root`. Desmonta as partições e reinicia:

```bash
umount -R /mnt
reboot
```

*(Entra agora na BIOS e ativa o **Secure Boot** antes de arrancar no novo sistema).*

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
