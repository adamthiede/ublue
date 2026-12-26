#!/bin/bash

set -ouex pipefail

dnfrm () {
	if rpm -q $1 ; then
		dnf5 remove -y $1
	fi
}

# fedora-repos-ostree: enable rebasing back to fedora official branches
COMMON_PKGS="tailscale gvfs-nfs syncthing fedora-repos-ostree"

SILVERBLUE_PKGS="gnome-tweaks"
if rpm -q gnome-shell && [ -n "$SILVERBLUE_PKGS" ]; then
  dnf5 install -y $COMMON_PKGS $SILVERBLUE_PKGS --allowerasing
fi

SWAY_PKGS="j4-dmenu-desktop bemenu rbw vim-default-editor wlsunset kanshi mpv ffmpeg yt-dlp adw-gtk3-theme NetworkManager-tui fzf ripgrep xfce-polkit neovim"
if rpm -q sway && [ -n "$SWAY_PKGS" ]; then
  sed -e 's/default.jxl/default-dark.jxl/' -i /usr/share/sddm/themes/03-sway-fedora/theme.conf
  cp -r /ctx/sway-etc/* /etc/
  cp -r /ctx/bin/* /usr/bin/
  dnf5 install -y https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
  dnf5 swap -y ffmpeg-free ffmpeg --allowerasing
  dnf5 install -y intel-media-driver $COMMON_PKGS $SWAY_PKGS --allowerasing --setopt install_weak_deps=False
  git clone --depth=1 https://gitlab.nura.eco/nura/coldbrew /usr/share/coldbrew && ln -s /usr/share/coldbrew/coldbrew /usr/bin/coldbrew
  mkdir -p /usr/share/misc && cp /ctx/flatpak-overrides-global /usr/share/misc/
  cp /ctx/flatpak-overrides.conf /usr/lib/tmpfiles.d/
  cp /ctx/99_customimage.gschema.override /usr/share/glib-2.0/schemas/
  glib-compile-schemas /usr/share/glib-2.0/schemas/
fi

# remove firefox; flatpak preferred
dnfrm firefox
dnfrm ModemManager
dnfrm opensc

dnf5 clean all

# enable tailscale and auto updates
echo -e "[Daemon]\nAutomaticUpdatePolicy=stage" > /etc/rpm-ostreed.conf
systemctl enable tailscaled.service
systemctl enable rpm-ostreed-automatic.timer

# test and install browser policies.
# brave flatpak can see /etc, but firefox flatpak reads from /var/lib/flatpak extension path
jq . /ctx/brave-policy.json
jq . /ctx/firefox-policies.json
mkdir -p /etc/brave/policies/managed/
cp /ctx/brave-policy.json /etc/brave/policies/managed/policy.json
mkdir -p /etc/firefox/policies/
cp /ctx/firefox-policies.json /etc/firefox/policies/policies.json
cp /ctx/firefox-flatpak-policies.conf /usr/lib/tmpfiles.d/

# ssh
cp /ctx/sshd_secure.conf /etc/ssh/sshd_config.d/

# install custom systemd services
cp /ctx/systemd/* /usr/lib/systemd/system/
systemctl enable update-flatpaks.timer
