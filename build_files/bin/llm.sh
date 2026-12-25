#!/usr/bin/env bash
name="opencode-$(date +%s)"
podman run --pull=newer --name=$name --userns=keep-id --rm -v $PWD:/home/user/project --security-opt label=disable -it registry.gitlab.com/adamthiede/opencode-docker:latest opencode $@
