#!/usr/bin/env bash
url="$(wl-paste)"
mpv "$url" || notify-send "opening $url failed"
wl-copy -c
