#!/bin/sh
printf '\033c\033]0;%s\a' Quake
base_path="$(dirname "$(realpath "$0")")"
"$base_path/Quake.x86_64" "$@"
