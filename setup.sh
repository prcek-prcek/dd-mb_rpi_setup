#!/usr/bin/env -S bash -o pipefail

#
# Run this script for basic settings of DD-MB server
# on freshly installed Debian (Rapberry Pi OS) host
#

# Actions done by this script are quite intrusive, so
# don't run it on your computer


# self disabling code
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
REQUIRED_PACKAGES=(npm nodejs nginx sudo wget dnsmasq jq curl)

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
# update system and install packages
#
apt-get update
apt-get -y upgrade
apt-get -y install "${REQUIRED_PACKAGES[@]}"
apt-get -y install "${UTILITY_PACKAGES[@]}"


#
# RPi specific stuff
#
if ( _is_system_rpi ); then
    echo "Running on $model"
    # add display rotation to the command line options, if not configured
    grep -q 'video=' /boot/firmware/cmdline.txt
    if [ $? -ne 0 ]; then
        sed -i 's/\(^.*\)$/\1 video=DSI-1:720x1280@60,rotate=270/' '/boot/firmware/cmdline.txt'
    fi
    # remove /etc/issue.d/IP.issue we will install our own issue
    rm -r /etc/issue.d/IP.issue
fi


#
# create user, if needed
#
id "$N_USER"
if [ $? -ne 0 ]; then
    /usr/sbin/adduser --home "$N_HOME" --comment "" --disabled-password "$N_USER"
    echo "${N_PW}" | passwd --stdin ${N_USER}
else
    # set N_HOME to the user's home dir
    N_HOME=$(getent passwd "$(id -u "${N_USER}")" | cut -d: -f6)
    # other possible method
    # N_HOME=$(bash -c "cd ~$(printf %q "$N_USER") && pwd")
    if [ $? -ne 0 ]; then
        # home dir or user does not exist
        _fail "cannot find home dir for user '${N_USER}'"
    fi
fi
# check the dir exists and it is a dir
if [ ! -e "$N_HOME" ]; then
    mkdir -p "$N_HOME"
fi
if [ ! -d "$N_HOME" ]; then
    _fail "possible homedir '$N_HOME' for user '$N_USER' is not a directory!"
fi

#
# copy scripts and configs
#
my_dir=$(dirname "$0")
pushd "$my_dir" || _fail "cannot cd to $my_dir"

# user helper for new version installation
tgt="${N_HOME}/install_new_version.sh"
_replace_template ./home/mb/install_new_version.sh.template "$tgt"
ln -s "$tgt" "${N_HOME}/upgrade_to_new_version.sh"
chown "$N_USER":"$N_USER" "$tgt"
chmod u+x "$tgt"

# user helper for downloading the latest version
tgt="$N_HOME/download_new_version.sh"
_replace_template ./home/mb/download_new_version.sh.template "$tgt"
chown "$N_USER":"$N_USER" "$tgt"
chmod u+x "$tgt"

# user helper for downloading and installing the latest version
tgt="$N_HOME/deploy_latest_version.sh"
_replace_template ./home/mb/deploy_latest_version.sh.template "$tgt"
chown "$N_USER":"$N_USER" "$tgt"
chmod u+x "$tgt"

# systemd unit file for the dd-mb service
tgt="/etc/systemd/system/${N_SERVICE_NAME}.service"
_replace_template "./etc/systemd/system/mb-dd.service.template" "$tgt"
chown root:root "$tgt"
systemctl daemon-reload
systemctl enable "${N_SERVICE_NAME}.service"

# sudoers to allow the user restarting the service
tgt="/etc/sudoers.d/099_${N_SERVICE_NAME}"
_replace_template ./etc/sudoers.d/099_mb-dd.template "$tgt"
chown root:root "$tgt"
chmod 0440 "$tgt"

# nginx configuration - it is quite intrusive
tgt="/etc/nginx/sites-available/${N_SERVICE_NAME}"
_replace_template ./etc/nginx/sites-available/mb-dd.template "$tgt"
chmod 0644 "$tgt"
tgt="/etc/nginx/conf.d/${N_SERVICE_NAME}.dd.location"
_replace_template ./etc/nginx/conf.d/dd.location.template "$tgt"
pushd /etc/nginx/sites-enabled/ || _fail "Cannot cd to /etc/nginx/sites-enabled"
rm -f ./*
ln -s "../sites-available/${N_SERVICE_NAME}"
popd

# eye-candy
tgt="/etc/issue"
_replace_template ./etc/issue.template "$tgt"

tgt="$N_HOME/.motd"
_replace_template ./home/mb/.motd.template "$tgt"
chown "$N_USER":"$N_USER" "$tgt"
echo 'cat ${HOME}/.motd' >> "${N_HOME}/.bashrc"

# dnsmasq
tgt="/etc/hosts_${N_SERVICE_NAME}"
_replace_template "./etc/hosts_addn_dnsmasq.template" "$tgt"
echo -n "${N_IP}" >> "$tgt"
for host in "${N_SERVERNAMES[@]}"; do
    echo -n " ${host}" >> "$tgt"
    for domain in "${N_DOMAINS[@]}"; do
        echo -n " ${host}.${domain}" >> "$tgt"
    done
done
echo "" >> "$tgt"
chmod gou+r "$tgt"
tgt="/etc/dnsmasq.d/addn_hosts"
_replace_template ./etc/dnsmasq.d/addn_hosts.template "$tgt"

# generate some locales if needed
src="/usr/share/i18n/SUPPORTED"
tgt="/etc/locale.gen"
tmp=$(mktemp)
grep '^cs_.*' < "$src" >> "$tmp"
grep '^de_.*' < "$src" >> "$tmp"
grep '^en_.*' < "$src" >> "$tmp"
grep '^hu_.*' < "$src" >> "$tmp"
grep '^pl_.*' < "$src" >> "$tmp"
grep '^sk_.*' < "$src" >> "$tmp"
if ( ! grep -q "^${N_LOCALE}" "$tmp" ); then
    echo "$N_LOCALE" >> "$tmp"
fi
echo "This step will generate a bunch of locales to prevent weird"
echo "  messages after sshing from various systems"
echo ""
echo " It takes some (rather long) time"
echo ""
echo "After it the default system locale will be set to en_US.UTF-8"

mv "$tmp" "$tgt"
/usr/sbin/locale-gen

update-locale LANG=en_US.UTF-8
echo "LC_TIME=$N_LOCALE" >> /etc/locale.conf
echo "LC_PAPER=$N_LOCALE" >> /etc/locale.conf
echo "LC_MEASUREMENT=$N_LOCALE" >> /etc/locale.conf
echo "LC_MONETARY=$N_LOCALE" >> /etc/locale.conf


# timezone
timedatectl set-timezone "$N_TIMEZONE"


popd

#
# restart services
#
systemctl restart nginx
systemctl restart dnsmasq

#
# install the latest version of dd-mb, if feasible and possible 
#
if [ $N_DEPLOY -eq 1 ]; then
    sudo -i -u "${N_USER}" "${N_HOME}/deploy_latest_version.sh"
else
    echo ""
    echo "DD-MB app was NOT deployed, you need to do it manually as $N_USER user"
    echo ""
fi


#
# block running this script again
#
sed -i 's/^##_##//' "$0"

#
#
#
echo ""
echo "#####"
echo ""
echo "You can reboot your server now"
echo ""
echo ""

