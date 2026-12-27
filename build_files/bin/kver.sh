#!/bin/sh
kver=$(uname -r)
lines=$(find /lib/modules/ -type d -mindepth 1 -maxdepth 1 -name $kver | wc -l)
if [ $lines -gt 0 ];then
    echo "$kver"
else
    echo "$kver !!"
fi
