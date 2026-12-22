#!/usr/bin/env bash
# mpv --quiet --video=no \
# 	https://www.youtube.com/watch?v=rFZHOHl-L8A

CHANNEL='@LofiGirl'
TITLE='lofi hip hop radio 📚 beats to relax/study to'

url=$(yt-dlp -J --flat-playlist "https://www.youtube.com/$CHANNEL/streams"|jq --arg title "$TITLE" -r '.entries[]|select(.title == $title)|.url')

mpv --quiet --video=no "$url"
