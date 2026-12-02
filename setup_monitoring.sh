#!/usr/bin/env -S bash -o pipefail

# auto disabling code
##_##if [ "$1" != "--force" ]; then
##_##   echo "this script was already run on this system"
##_##   exit 0
##_##fi


# load config from external file
cfg="$(dirname $0)/config"
. "${cfg}"

# load helper functions from external file
lib="$(dirname $0)/setup.lib"
. "${lib}"

# packages needed
REQUIRED_PACKAGES=(mrtg rrdtool librrds-perl fcgiwrap sysstat libcgi-pm-perl libfcgi-perl )

#
# check we're running on a supported OS
#
if ( ! _is_os_supported ); then
    _fail1 "Sorry only debian OS is supported at the moment"
fi


#
# check we're running as root
#
if ( ! _am_i_root ); then
    _fail1 "Sorry, this script has to be run with superuser (root) privileges"
fi

#
# install packages
#
apt-get update
apt-get -y install "${REQUIRED_PACKAGES[@]}"


#
# install
#

#
# RPi specific stuff
#
if ( _is_system_rpi ); then
    : # NOP
fi

#
# copy scripts and configs
#
my_dir=$(dirname "$0")
pushd "$my_dir" || _fail "cannot cd to $my_dir"

# sudoers
tgt="/etc/sudoers.d/098_mrtg"
_replace_template ".${tgt}.template" "$tgt"
chown root:root "$tgt"
chmod 0440 "$tgt"

systemctl --no-pager stop mrtg
# mrtg systemd unit file
tgt="/etc/systemd/system/mrtg.service"
_replace_template ".${tgt}.template" "$tgt"
# mrtg configuration
mrtg_conf_d="/etc/mrtg/conf.d/"
mkdir -p "$mrtg_conf_d"
# helper scripts
cp -a ./usr/local/bin/mrtg /usr/local/bin/mrtg
chmod -R gou+x /usr/local/bin/mrtg
# main mrtg config
tgt="/etc/mrtg/mrtg.cfg"
_replace_template ".${tgt}.template" "$tgt"
# eth0
tgt="${mrtg_conf_d}/eth0.cfg"
IF_NAME="eth0" _replace_template ".${mrtg_conf_d}/net_iface.cfg.template" "$tgt"
# memory
tgt="${mrtg_conf_d}/mem.cfg"
_replace_template ".${tgt}.template" "$tgt"
# cpu load
for cpu in $(/usr/local/bin/mrtg/cpu.sh list); do
    tgt="${mrtg_conf_d}/cpu_load_${cpu}.cfg"
    CPU_ID="$cpu" _replace_template ".${mrtg_conf_d}/cpu_load_N.cfg.template" "$tgt"
done
# filesystems
tgt="${mrtg_conf_d}/filesystem.cfg"
_replace_template ".${tgt}.template" "$tgt"
# RPi stuff
# temperature
if ( _is_system_rpi ); then
    case $(_is_system_rpi ver) in
        5)
            tgt="${mrtg_conf_d}/rpi5_temp.cfg"
            ;;
        *)
            tgt="${mrtg_conf_d}/rpiX_temp.cfg"
            ;;
    esac
    _replace_template ".${tgt}.template" "$tgt"
    # throttling for RPi
    tgt="${mrtg_conf_d}/rpi_throttle.cfg"
    _replace_template ".${tgt}.template" "$tgt"
fi
# processes
for p in nginx node; do
    tgt="${mrtg_conf_d}/process_${p}.cfg"
    PROCESS_NAME="$p" PROCESS_PATTERN="^$p$" _replace_template ".${mrtg_conf_d}/process_N.cfg.template" "$tgt"
done
# Add all the files to main mrtg.conf
find "${mrtg_conf_d}" -iname '*.cfg' -print | sed 's/^/Include: /' >> /etc/mrtg/mrtg.cfg
chown -R mrtg:www-data /etc/mrtg
chmod -R gou+r /etc/mrtg

# mrtg-rrd installation
mkdir -p /var/www/stats
cp ./var/www/stats/mrtg-rrd.fcgi /var/www/stats/
chmod gou+x /var/www/stats/mrtg-rrd.fcgi
tgt="/var/www/stats/index.html"
_replace_template ".${tgt}.template" "$tgt"
cp ./var/www/stats/favicon.ico /var/www/stats/favicon.ico
chown -R www-data:www-data /var/www

# nginx configuration for mrtg
tgt="/etc/nginx/conf.d/${N_SERVICE_NAME}.stats.location"
_replace_template ./etc/nginx/conf.d/stats.location.template "$tgt"
chmod 0644 "$tgt"

popd

#
# restart services
#
systemctl daemon-reload
systemctl enable mrtg.service
systemctl --no-pager restart nginx
systemctl --no-pager restart mrtg


#
# block running this script again
#
sed -i 's/^##_##//' "$0"

