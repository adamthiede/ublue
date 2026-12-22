#!/bin/sh
# ideally: swaymsg input type:touchpad events toggle
# this doesn't work on the first send though
tp=$(swaymsg -t get_inputs|jq -r '.[] | select(.type=="touchpad") | .libinput.send_events')
if [[ "$tp" == "enabled" ]];then
	swaymsg input type:touchpad events disabled
else
	swaymsg input type:touchpad events enabled
fi
