#!/usr/bin/env bash
name="opencode-$(date +%s)"
if [[ "$PWD" == "$HOME" ]];then
	echo "Not running with whole home directory mapped."
	exit 0
fi
podman run --pull=newer --name=$name --userns=keep-id -it --rm -v $PWD:/home/user/project --security-opt label=disable -it registry.gitlab.com/adamthiede/opencode-docker:latest opencode $@
