#!/bin/bash

current1=$(brightnessctl i|awk '/Current brightness:/{print $4}')
current="${current1:1:-2}"

if [[ "$1" == "up" || "$1" == "u" ]]; then
    if [[ $current -lt 85 ]];then
	brightnessctl set +5%
    fi
fi
if [[ "$1" == "down" || "$1" == "d" ]]; then
    # only decrease brightness down to 5%
    if [[ $current -gt 5 ]];then
	brightnessctl set 5%-
    fi
fi

