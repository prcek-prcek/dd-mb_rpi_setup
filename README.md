# dd-mb_rpi_setup
Helper scripts to prepare RPi as a server running DD-MB[^1]
It should work on any Debian-13 host as well, but it was not tested.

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
linux commands
wget url_to_the_SD_card_image
xz -d imagename
dd if=imagename of=/dev/sda bs=1M   # change the /dev/sda accordingly
    ```

[^1]: [https://github.com/LojzaLlojt/dd-mb](https://github.com/LojzaLlojt/dd-mb)
[^2]: [https://www.raspberrypi.com/software/operating-systems/](https://www.raspberrypi.com/software/operating-systems/)
[^3]: [https://www.raspberrypi.com/software/](https://www.raspberrypi.com/software/)
