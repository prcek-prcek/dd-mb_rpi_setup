# dd-mb_rpi_setup
Helper scripts for setting up a Raspberry Pi as a server running DD-MB [^1].  
The scripts should also work on any Debian 13 host, but this has not been tested.

## What the scripts install and configure
* DD-MB NodeJS app
* nginx as a reverse proxy for DD-MB NodeJS app
* A DNS server that resolves the server name (you can use it with a DHCP server
  on your modelling-meeting LAN)
* user and scripts for deploying and updating DD-MB
* optional hardware and operating system statistics collection

# Steps to use the scripts
## Prepare Raspberry Pi
* Download a Raspberry Pi OS Lite image [^2] and write it to an SD card. You can use Raspberry Pi Imager [^3].

```
# Linux commands
wget url_to_the_SD_card_image
xz -d imagename
```
> [!CAUTION]
> Double-check the device (/dev/sda) name! If you use wrong one, you irreversibly destroy your data.
```
sudo dd if=imagename of=/dev/sda bs=1M   # change /dev/sda to match your device
```
* Enable SSH and create an admin account. Windows users can refer to [^4].
  * Enable SSH:
    * Mount the SD card's boot partition (the smaller one, usually the first).
    * Create an empty file named `ssh` in its top-level directory.
    * Unmount the SD card.  
    `# Linux commands`  
    `mount /dev/sda1 /mnt && touch /mnt/ssh && umount /mnt`

  * Create the admin user in advance:
    * Generate an encrypted password.
    * Mount the SD card's boot partition (the smaller one, usually the first).
    * Create a file named `userconf.txt` in its top-level directory. It should
      contain a single line in `username:encrypted_password` format.
    * Unmount the SD card.  
    `# Linux commands`  
     <a name="admin-password-setting"></a>
    `pw=$(echo 'mypassword' | openssl passwd -6 -stdin)  # change the mypassword to your desired password`  
    `usr='admin'  # change the username admin to your desired name of an admin account`  
    `mount /dev/sda1 /mnt && echo "${usr}:${pw}" > /mnt/userconf.txt && umount /mnt`

* Remove the SD card from your PC and insert it into your Raspberry Pi.
* Connect your Raspberry Pi to a network where it can be reached from your computer and has access to the Internet.
## Download scripts and run them
* Log in to your Raspberry Pi as the admin user you created, either over SSH or at the console.  
   Windows users will need an SSH client. I used PuTTY [^5] in the past.  
   Find your Raspberry Pi's IP address. If a screen is connected, it may be shown there; otherwise, check your DHCP log or use another method.  
   `IP=rpi_IP_you_found_out`  
   `ssh ${usr}@${IP}`  
    When prompted, enter the [password you set](#admin-password-setting) while creating the admin account.

* Install the `unzip` utility on the Raspberry Pi.  
  `sudo apt-get install unzip`  
    If prompted, enter the [password you set](#admin-password-setting) earlier.
  
* Download the script archive and extract it into a new directory.  
  `wget 'https://github.com/prcek-prcek/dd-mb_rpi_setup/archive/refs/heads/main.zip'`  
  `unzip ./main.zip && mv dd-mb_rpi_setup-main rpi_setup`  
* Edit the configuration file to suit your needs and environment.  
  The comments in the file explain the available settings.  
  `nano ./rpi_setup/config`
> [!CAUTION]
> I strongly recommend changing at least the password for DD-MB operator.

* Run `setup.sh` as root using `sudo`.  
  `sudo ./rpi_setup/setup.sh`  
  If prompted, enter the [password you set](#admin-password-setting) earlier.  
  The script may take a while to run. It will:
  * update packages
  * install additional required packages
  * create an account for the DD-MB app operator. DD-MB runs with this user's limited permissions.
  * install the latest version of DD-MB
  * configure systemd unit to start DD-MB automatically
  * apply additional configuration

## Optional: Configure statistics collection
  1. `sudo ./rpi_setup/setup_monitoring.sh`

## Reboot the Raspberry Pi
  1. `sudo reboot`  
       After the Raspberry Pi reboots, your DD-MB instance should be available at  
       `http://IP_OF_RPi/`  # replace IP_OF_RPi with the Raspberry Pi's IP address.  
       If you configured statistics collection, graphs should be available at  
       `http://IP_OF_RPi/stats/`


[^1]: [https://github.com/LojzaLlojt/dd-mb](https://github.com/LojzaLlojt/dd-mb)
[^2]: [https://www.raspberrypi.com/software/operating-systems/](https://www.raspberrypi.com/software/operating-systems/)
[^3]: [https://www.raspberrypi.com/software/](https://www.raspberrypi.com/software/)
[^4]: [https://raspberry.tips/en/raspberrypi-tutorials/enable-ssh-on-raspberry-pi-new-method-for-bookworm-2026](https://raspberry.tips/en/raspberrypi-tutorials/enable-ssh-on-raspberry-pi-new-method-for-bookworm-2026)
[^5]: [https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html)
