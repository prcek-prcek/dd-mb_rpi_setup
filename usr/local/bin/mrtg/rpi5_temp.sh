#!/bin/bash

#
# reports current remperatures (multiplied by 1000) as can be read 
# from /sys/hwmon/xxxx pseudo filesystem
#
# format is 
# first line (In value) CPU temperature
# second line (Out) RP1 periferial chipset temperature
# and two blank lines, so it can be used for MRTG as an external script
#
#

cpu_temp='UNKNOWN'
rp1_temp='UNKNOWN'

for p in $(find /sys/class/hwmon -iname 'hwmon[0-9]*'); do
	n=$(cat "${p}/name")
	if [ "$n" == "rp1_adc" ]; then
		rp1_temp=$(cat "${p}/temp1_input")
	elif [ "$n" == "cpu_thermal" ]; then 
		cpu_temp=$(cat "${p}/temp1_input")
	else
		: # NOP
	fi
done

echo $cpu_temp
echo $rp1_temp
echo " "
echo " "

