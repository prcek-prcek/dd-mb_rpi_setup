#!/bin/bash

#
# reports basic CPU usage
#
# first param
# list = list available cores (including all)
# all = aggregated for all cores
# number = single core stat
#
# second param
# missing
# 	first line USR load in %
# 	second line SYS load in %
# "idle"
#	first line IDLE in %
#	second line "100"
# "io_irq
# 	first line iowait in %
# 	second line irq in %

_help() {
	echo "help"
}


list_cpus() {
	LANG=C mpstat -P ALL | tail -n+4 | sed 's/^[^ ]*\ *//;s/\ \ *.*//;'
}

get_stat() {
	case "$2" in
		idle)
			a=($(LANG=C mpstat -P ALL | tail -n+4 | grep "^[^ ]* \+${1} "))
			echo "${a[-1]}"
			echo "100"
			;;
		io_irq)
			a=($(LANG=C mpstat -P ALL | tail -n+4 | grep "^[^ ]* \+${1} "))
			echo "${a[5]}"
			echo "${a[6]}"
			;;
		*)
			a=($(LANG=C mpstat -P ALL | tail -n+4 | grep "^[^ ]* \+${1} "))
			echo ${a[2]}
			echo ${a[4]}
			;;
	esac
}

p="$1"
if [ -z "$p" ]; then
	_help
	exit 1
fi

case "$p" in
	list)
		list_cpus
		;;
	help|-h|--help|\?|/\?|-\?)
		_help
		exit 0
		;;
	*)
		get_stat "$p" "$2"
		# add two blank lines for MRTG satisfaction
		echo ""
		echo ""
		;;
esac
