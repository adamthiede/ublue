#!/bin/sh

menu_args='-W .6 -l 10 --tf #ffffff --hb #555555 --hf #ffffff -i'

case $1 in
    "run")
	bemenu-run -p "$" $menu_args
	;;
    "pipe")
	bemenu -p ">" $menu_args
	;;
    "")
	bemenu -p ">" $menu_args
	;;
    *)
	bemenu $menu_args
	;;
esac
