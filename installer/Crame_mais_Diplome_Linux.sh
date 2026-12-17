#!/bin/sh
printf '\033c\033]0;%s\a' Cramé mais Diplômé
base_path="$(dirname "$(realpath "$0")")"
"$base_path/Crame_mais_Diplome_Linux.x86_64" "$@"
