# dd-mb_rpi_setup
Pomocné skripty pro nastavení Raspberry Pi jako serveru s aplikací DD-MB [^1].  
Skripty by měly fungovat také na libovolném hostiteli s Debianem 13, ale tato funkcionalita se netestuje.

## Co skripty nainstalují a nastaví
* aplikaci DD-MB pro Node.js
* nginx jako reverzní proxy pro aplikaci DD-MB pro Node.js
* DNS server, který překládá název serveru (můžete ho používat společně s DHCP serverem
  ve své síti na modelářském setkání)
* uživatele a skripty pro nasazení aktualizaci DD-MB
* volitelný sběr statisik o hardwaru a operačním systému

# Postup použití skriptů
## Příprava Raspberry Pi
* Stáhněte image Raspberry Pi OS Lite [^2] a zapište jej na SD kartu. Můžete použít Raspberry Pi Imager [^3].
```
# Příkazy pro Linux
wget url_to_the_SD_card_image
xz -d imagename
dd if=imagename of=/dev/sda bs=1M   # změňte /dev/sda podle označení svého zařízení
```
* Povolte SSH a vytvořte účet správce. Uživatelé Windows mohou postupovat podle [^4].
  * Povolení SSH:
    * Připojte oddíl boot SD karty (menší oddíl, obvykle první).
    * V jeho kořenovém adresáři vytvořte prázdný soubor s názvem `ssh`.
    * Odpojte SD kartu.  
    `# Příkazy pro Linux`  
    `mount /dev/sda1 /mnt && touch /mnt/ssh && umount /mnt`

  * Předem vytvořte účet správce:
    * Vygenerujte zašifrované heslo.
    * Připojte oddíl boot SD karty (menší oddíl, obvykle první).
    * V jeho kořenovém adresáři vytvořte soubor `userconf.txt`. Měl by
      obsahovat jediný řádek ve formátu `username:encrypted_password`.
    * Odpojte SD kartu.  
    `# Příkazy pro Linux`  
     <a name="admin-password-setting"></a>
    `pw=$(echo 'mypassword' | openssl passwd -6 -stdin)  # nahraďte mypassword požadovaným heslem`  
    `usr='admin'  # nahraďte admin požadovaným uživatelským jménem správce`  
    `mount /dev/sda1 /mnt && echo "${usr}:${pw}" > /mnt/userconf.txt && umount /mnt`

* Vyjměte SD kartu z počítače a vložte ji do Raspberry Pi.
* Připojte Raspberry Pi k síti, ve které bude dostupné z vašeho počítače a bude mít přístup k Internetu.
## Stažení a spuštění skriptů
* Přihlaste se k Raspberry Pi jako vytvořený správce, buď přes SSH, nebo přímo v konzoli.  
   Uživatelé Windows budou potřebovat SSH klienta. Dříve jsem používal PuTTY [^5].  
   Zjistěte IP adresu Raspberry Pi. Pokud je připojená obrazovka, může být zobrazena na ní; jinak ji zjistěte například v záznamu DHCP serveru.  
   `IP=rpi_IP_you_found_out`  
   `ssh ${usr}@${IP}`  
    Po výzvě zadejte [heslo, které jste nastavili](#admin-password-setting) při vytváření účtu správce.

* Nainstalujte na Raspberry Pi nástroj `unzip`.  
  `sudo apt-get install unzip`  
    Pokud budete vyzváni, zadejte [dříve nastavené heslo](#admin-password-setting).
  
* Stáhněte archiv se skripty a rozbalte ho do nového adresáře.  
  `wget 'https://github.com/prcek-prcek/dd-mb_rpi_setup/archive/refs/heads/main.zip'`  
  `unzip ./main.zip && mv dd-mb_rpi_setup-main rpi_setup`  
* Upravte konfigurační soubor podle svých potřeb a prostředí.  
  Komentáře v souboru vysvětlují dostupná nastavení.  
  `nano ./rpi_setup/config`
> [!CAUTION]
> Důrazně doporučuji změnit alespoň heslo uživatele aplikace DD-MB.

* Spusťte `setup.sh` jako správce systému pomocí `sudo`.  
  `sudo ./rpi_setup/setup.sh`  
  Pokud budete vyzváni, zadejte [dříve nastavené heslo](#admin-password-setting).  
  Spuštění skriptu může chvíli trvat. Skript:
  * aktualizuje balíčky
  * nainstaluje další potřebné balíčky
  * vytvoří účet pro provozovatele aplikace DD-MB. Aplikace DD-MB poběží s omezenými oprávněními tohoto uživatele.
  * nainstaluje nejnovější verzi DD-MB
  * nastaví jednotku systemd pro automatické spouštění DD-MB
  * provede další konfiguraci

## Volitelné: nastavení sběru statistik
  1. `sudo ./rpi_setup/setup_monitoring.sh`

## Restart Raspberry Pi
  1. `sudo reboot`  
       Po restartu Raspberry Pi bude vaše instance DD-MB dostupná na adrese  
       `http://IP_OF_RPi/`  # nahraďte IP_OF_RPi IP adresou Raspberry Pi.  
       Pokud jste nastavili sběr statistik, grafy budou dostupné na adrese  
       `http://IP_OF_RPi/stats/`


[^1]: [https://github.com/LojzaLlojt/dd-mb](https://github.com/LojzaLlojt/dd-mb)
[^2]: [https://www.raspberrypi.com/software/operating-systems/](https://www.raspberrypi.com/software/operating-systems/)
[^3]: [https://www.raspberrypi.com/software/](https://www.raspberrypi.com/software/)
[^4]: [https://raspberry.tips/en/raspberrypi-tutorials/enable-ssh-on-raspberry-pi-new-method-for-bookworm-2026](https://raspberry.tips/en/raspberrypi-tutorials/enable-ssh-on-raspberry-pi-new-method-for-bookworm-2026)
[^5]: [https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html)
