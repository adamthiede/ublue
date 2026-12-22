#!/bin/bash

set -ouex pipefail

# add necessary system packages
# add fedora-repos-ostree to enable rebasing back to silverblue
# remove firefox - use from flathub
COMMON_PKGS="tailscale gvfs-nfs syncthing fedora-repos-ostree"
SILVERBLUE_PKGS="gnome-tweaks"
SWAY_PKGS="j4-dmenu-desktop bemenu rbw vim-default-editor wlsunset kanshi mpv ffmpeg yt-dlp"

dnf5 install -y $COMMON_PKGS --allowerasing
if rpm -q gnome-shell && [ -n "$SILVERBLUE_PKGS" ]; then
  dnf5 install -y $SILVERBLUE_PKGS --allowerasing
fi
if rpm -q sway && [ -n "$SWAY_PKGS" ]; then
  dnf5 install -y $SWAY_PKGS --allowerasing
  sed -e 's/default.jxl/default-dark.jxl/' -i /usr/share/sddm/themes/03-sway-fedora/theme.conf
  cp -r /ctx/sway-etc/* /etc/
  cp -r /ctx/bin/* /usr/local/bin/
fi

if rpm -q firefox; then
  dnf5 remove -y firefox
fi
dnf5 clean all

# enable tailscale and auto updates
echo -e "[Daemon]\nAutomaticUpdatePolicy=stage" > /etc/rpm-ostreed.conf
systemctl enable tailscaled.service
systemctl enable rpm-ostreed-automatic.timer

# test and install browser policies.
# brave flatpak can see /etc, but firefox needs extra service to copy to /var from /etc
jq . /ctx/brave-policy.json
jq . /ctx/firefox-policies.json
mkdir -p /etc/brave/policies/managed/
cp /ctx/brave-policy.json /etc/brave/policies/managed/policy.json
mkdir -p /etc/firefox/policies/
cp /ctx/firefox-policies.json /etc/firefox/policies/policies.json

# add personal gschema override, disabled for now
#cp /ctx/99_customimage.gschema.override /usr/share/glib-2.0/schemas/
#glib-compile-schemas /usr/share/glib-2.0/schemas/

# install custom systemd services
cp /ctx/*.service /usr/lib/systemd/system/
cp /ctx/*.timer /usr/lib/systemd/system/
systemctl enable update-flatpaks.timer
systemctl enable firefox-policies.timer
