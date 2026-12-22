#!/usr/bin/env bash
server="movies"
dir="/mnt/data/video/Movies"
movie=$(ssh $server ls $dir/*.mp4 $dir/*/*.mp4 $dir/*.mkv $dir/*/*.mkv | fzf)
echo $movie
mpv --stream-lavf-o=verify=0 2>/dev/null "sftp://$server$movie"
