#!/bin/bash
# need to get environment variable to run unattended
#export $(cat /proc/$(pgrep -u ${USER} ^phosh$)/environ |grep DBUS_SESSION_BUS_ADDRESS)
#export DBUS_SESSION_BUS_ADDRESS="$(cat /dev/shm/user/${UID}/dbus.bus)"

lt="adw-gtk3"
dt="adw-gtk3-dark"

curtheme=$(gsettings get org.gnome.desktop.interface gtk-theme)
scheme=$(gsettings get org.gnome.desktop.interface color-scheme)
echo $scheme

setlight() {
	gsettings set org.gnome.desktop.interface gtk-theme $lt
	gsettings set org.gnome.desktop.interface color-scheme default
	sed -i -e 's/^set background=dark/set background=light/' $HOME/.vimrc
	sed -i -e 's/^o.background = "dark"/o.background = "light"/' $HOME/.config/nvim/init.lua
	sed -i -e 's/dark.toml/light.toml/' $HOME/.config/alacritty/alacritty.toml
	sed -i -e 's/initial-color-theme=dark/initial-color-theme=light/' $HOME/.config/foot/foot.ini
	pkill -USR2 foot
}
setdark() {
	gsettings set org.gnome.desktop.interface gtk-theme $dt
	gsettings set org.gnome.desktop.interface color-scheme prefer-dark
	sed -i -e 's/^set background=light/set background=dark/' $HOME/.vimrc
	sed -i -e 's/^o.background = "light"/o.background = "dark"/' $HOME/.config/nvim/init.lua
	sed -i -e 's/light.toml/dark.toml/' $HOME/.config/alacritty/alacritty.toml
	sed -i -e 's/initial-color-theme=light/initial-color-theme=dark/' $HOME/.config/foot/foot.ini
	pkill -USR1 foot
}
swap(){
    if [ $scheme == "'default'" ];then
		setdark
    elif [ $scheme == "'prefer-dark'" ];then
		setlight
    fi
}

case "${1}" in
	"dark")
		setdark
		;;
	"light")
		setlight
		;;
	"")
		swap
		;;
	*)
		swap
		;;
esac

