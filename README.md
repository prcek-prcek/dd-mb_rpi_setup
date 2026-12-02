# dd-mb_rpi_setup
Helper scripts to prepare a Raspberry Pi as a server running DD-MB [^1]  
Script should work on any Debian-13 host as well, but it was not tested.

## It will install and set up
* DD-MB NodeJS app
* nginx as a reverse proxy for DD-MB NodeJS app
* DNS server resolving sever name (you can use it together with DHCP server
  in your LAN on modellers meeting)
* user and scripts for deploying and updating DD-MB
* optionally generating HW and OS stats

# steps to use it
## Prepare Raspberry Pi
* Download a Raspberry Pi OS image, version Lite [^2] and place it onto a SD card. You can use a Raspberry Pi Imager [^3]
```
# linux commands
wget url_to_the_SD_card_image
xz -d imagename
dd if=imagename of=/dev/sda bs=1M   # change the /dev/sda accordingly
```
* Enable sshd and create an admin account  
  Windows users can use [^4] for reference
  * enable ssh
    * Mount the SD card boot partition (smaller, usually first one)
    * create and empty file named "ssh" in top level directory of it
    * unmount the SD card  
    `# linux commands`  
    `mount /dev/sda1 /mnt && touch /mnt/ssh && umount /mnt`

  * Create the admin user in advance.
    * Generate encrypted password.
    * Mount the SD card boot partition (smaller, usually first one).
    * Create file userconf.txt in top level directory of it.  
      Content of the file will contain a sigle line in `username:encrypted_password` format.
    * Unmount SD card.  
    `# linux commands`  
     <a name="admin-password-setting"></a>
    `pw=$(echo 'mypassword' | openssl passwd -6 -stdin)  # change the mypassword to your desired password`  
    `usr='admin'  # change the username admin to your desired name of an admin account`  
    `mount /dev/sda1 /mnt && echo "${usr}:${pw}" > /mnt/userconf.txt && umount /mnt`

* Remove SD card from your PC and insert it into your Raspberry Pi.
* Connect your Raspberry Pi to a network where it can be reached from your computer and also will  have access to the Internet.
## Download scripts and run them
* Log in to your Raspberry Pi as the admin user you've created, either over ssh or on the console.  
   Windows users have to use a ssh client (for ssh connection o.c.). Long time ago I used to use putty [^5].  
   You'll need to get a Rapberry Pi IP address - if it has a screen connected, it should be shown there, otherwise you need to check your DHCP log or use other method to get it.  
   `IP=rpi_IPaddress_you_found_out`  
   `ssh ${usr}@${IP}`  
    Password you will be asked is the [password you've set up](#admin-password-setting) previously during creating the admin account.

* On the RPi install unzip utility.  
  `sudo apt-get install unzip`  
    Again, password you will be asked is the [password you've set up](#admin-password-setting) previously.
  
* Download the script archive and unpack it.  
  `wget 'https://github.com/prcek-prcek/dd-mb_rpi_setup/archive/refs/heads/main.zip'`  
  `unzip ./main.zip`  
* Edit config file, to fit your needs/environment.  
  Comments in the file should be explanatory enough.  
  `nano ./dd-mb_rpi_setup-main/config`
> [!CAUTION]
> I strongly recommend changing at least the password (N_PW line) for DD-MB operator.

* Run the setup.sh as root (using sudo command).  
  `sudo ./dd-mb_rpi_setup-main/setup.sh`  
  And again, in case you're asked for password, it is the [password you've set up](#admin-password-setting) previously.  
  Running the script takes a while. It will
  * update packages
  * install additional required packages
  * create a DD-MB app operator. DD-MB runs with limited permissions of this user.
  * install the latest version of DD-MB
  * configure systemd unit to start DD-MB automatically
  * some more configuration

## optional - Configure stats collecting
* `sudo ./dd-mb_rpi_setup-main/setup_monitoring.sh`

## Now it is time to reboot the Raspberry Pi
* `sudo reboot`  
  After raspberry Pi boots up, your DD-MB instance should be available at
  `http://IPaddress_OF_RPi/`  # please replace IPaddress_OF_RPi by IP address of the Raspberry Pi.  
  In case you configured stats collecting some graphs should be available at  
  `http://IPaddress_OF_RPi/stats/`

## More info
DD-MB is set up to run with limited permissions and store all data in the single directory
New version is installed to a new directory by default and thus does not have layout and other data you uploaded into previous version. Upgrading with keeping the data is very, very experimental functionality. Currently running version is determined by symlink `dd-mb-autostart` pointing to a current working dir.
### Deployment of a new DD-MB version
* ssh to your Raspberry Pi as a DD-MB operator.
  Username and password are configured in config file, default is dd.  
  `ssh dd@IPaddress_OF_RPi`
* There is a helper script for this task in home dir.  
  `./deploy_latest_version.sh`
  It downloads and installs the latest available DD-MB release.
  **In case of using it, the Raspberry Pi needs Internet access.**
* You can use `download_new_version.sh` and `install_new_version.sh`
  to only download or install new version archive.
* you can log out from the Raspberry Pi by pressing <Ctrl + D> or issuing `exit` command
### Rollback to a previously installed version
As the running version is determined from `dd-mb-autostart` symlink you can roll back to a previously used version by
* ssh to your Raspberry Pi as a DD-MB operator.
  Username and password are configured in config file, default is dd.  
  `ssh dd@IPaddress_OF_RPi`
* stopping the DD-MB service  
  `sudo systemctl stop dd-mb.service`
* editing the symlink to point to a different directory with DD-MB installation
* starting the DD-MB service again
  `sudo systemctl start dd-mb.service`
### Backup an instance
It might be feasible have a prepared configuration while running a different one i.e. for backup during testing or experimenting with a layout setup.
* ssh to your Raspberry Pi as a DD-MB operator.
  Username and password are configured in config file, default is dd.  
  `ssh dd@IPaddress_OF_RPi`
* stop the DD-MB service
  `sudo systemctl stop dd-mb.service`
* copy the whole working directory  
  `cp -a existing_directory_name new_directory_name`
* edit the symlink to point to the dir you want to
* start the DD-MB service again
  `sudo systemctl start dd-mb.service`

[^1]: [https://github.com/LojzaLlojt/dd-mb](https://github.com/LojzaLlojt/dd-mb)
[^2]: [https://www.raspberrypi.com/software/operating-systems/](https://www.raspberrypi.com/software/operating-systems/)
[^3]: [https://www.raspberrypi.com/software/](https://www.raspberrypi.com/software/)
[^4]: [https://raspberry.tips/en/raspberrypi-tutorials/enable-ssh-on-raspberry-pi-new-method-for-bookworm-2026](https://raspberry.tips/en/raspberrypi-tutorials/enable-ssh-on-raspberry-pi-new-method-for-bookworm-2026)
[^5]: [https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html)
