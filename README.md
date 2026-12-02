# dd-mb_rpi_setup
Helper scripts to prepare RPi as a server running DD-MB [^1]  
Script should work on any Debian-13 host as well, but it was not tested.

## It will install and set up
* DD-MB NodeJS app
* nginx as a reverse proxy for DD-MB NodeJS app
* DNS server resolving sever name (you can use it together with DHCP server
  in your LAN on modellers meeting)
* user and scripts for deploying and updating DD-MB
* optionally generating HW and OS stats

# steps to use it
## 1. Prepare Raspberry Pi
  1. Download a Raspberry Pi OS image, version Lite [^2] and place it onto a SD card. You can use a Raspberry Pi Imager [^3]
```
# linux commands
wget url_to_the_SD_card_image
xz -d imagename
dd if=imagename of=/dev/sda bs=1M   # change the /dev/sda accordingly
```
  2. Enable sshd and create an admin account  
  Windows user can use [^4] for reference
    2.1. enable ssh
     * Mount the SD card boot partition (smaller, usually first one)
     * create and empty file named "ssh" in top level directory of it
     * unmount the SD card
```
# linux commands
mount /dev/sda1 /mnt && touch /mnt/ssh && umount /mnt
```
    2.2. create the admin user in advance
<a name="admin-password-setting></a>
```
# linux commands
pw=$(echo 'mypassword' | openssl passwd -6 -stdin)  # change the mypassword to your desired password
usr='admin'  # change the username admin to your desired name of an admin account
```
      * Mount the SD card boot partition (smaller, usually first one)
      * create file userconf.txt in top level directory of it  
        content of the file will contain a sigle line in username:encrypted_password format
      * unmount SD card
```
mount /dev/sda1 /mnt && echo "${usr}:${pw}" > /mnt/userconf.txt && umount /mnt
```

  3. Remove SD card from your PC and insert it into your Raspberry Pi.
  4. Connect your Raspberry Pi to a network where it can be reached from your computer and also will  have access to the Internet.
## Download and run scripts
  1. log in as the user you've created either over ssh or on the console
    Windows users have to use a ssh client (for ssh connection o.c.). Long time ago I used to use putty [^5].
    you need to get a Rapberry Pi IP address - if it has a screen connected it should be shown there otherwise you need to check your DHCP log or use other method to get it.
```
IP=rpi_IP_you_found_out
ssh ${usr}@${IP}
```
    password you will be asked is the password you've [set up](#admin-password-setting) previously

  2. On the RPi install unzip utility
```
sudo apt-get install unzip
```
    again, password you will be asked is the password you've [set up](#admin-password-setting) previously
  3. download and unpack the script archive into a new directory
```
wget 'https://github.com/prcek-prcek/dd-mb_rpi_setup/archive/refs/heads/main.zip'
mkdir rpi_setup && pushd rpi_setup && unzip ../master.zip && popd
```
  4. edit config file, to fit your needs/environment
    comments in the file should be explanatory enough
> [!CAUTION]
> I strongly recommend changing at least the password for DD-MB operator
```
nano ./rpi_setup/config
```

  5. use sudo to become a root and run the setup.sh
```
sudo ./rpi_setup/setup.sh
```
    and again, in case you're asked for password, it is the password you've [set up](#admin-password-setting) previously
    running the script takes a while it will
      * update packages
      * install additional required packages
      * create a DD-MB app operator DD-MB runs with limited permissions of this user
      * install the latest version of DD-MB
      * configure systemd unit to start DD-MB automatically
      * some more configuration

## OPTIONAL - configure stats collecting
  1. `sudo ./rpi_setup/setup_monitoring.sh`

## Now it is time to reboot the Raspberry Pi
  1. `sudo reboot`
       after raspberry Pi boots again your DD-MB instance should be available at
       http://IP_OF_RPi/  # please replace IP_OF-RPi by IP address of the Raspberry Pi.
       in case you configured stats collecting some graphs should be available at  
       http://IP_OF_RPi/stats/




[^1]: [https://github.com/LojzaLlojt/dd-mb](https://github.com/LojzaLlojt/dd-mb)
[^2]: [https://www.raspberrypi.com/software/operating-systems/](https://www.raspberrypi.com/software/operating-systems/)
[^3]: [https://www.raspberrypi.com/software/](https://www.raspberrypi.com/software/)
[^4]: [https://raspberry.tips/en/raspberrypi-tutorials/enable-ssh-on-raspberry-pi-new-method-for-bookworm-2026](https://raspberry.tips/en/raspberrypi-tutorials/enable-ssh-on-raspberry-pi-new-method-for-bookworm-2026)
[^5]: [https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html)
