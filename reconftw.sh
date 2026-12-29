#!/usr/bin/env bash

SCRIPTPATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

source "${SCRIPTPATH}/lib/validation.sh"
source "${SCRIPTPATH}/modules/core.sh"
source "${SCRIPTPATH}/modules/web.sh"
source "${SCRIPTPATH}/modules/modes.sh"

while getopts 'u:t' opt; do
    case $opt in
        u) url=${OPTARG%/} ;;
        t) test_mode=true ;;
        *) exit 1 ;;
    esac
done
[[ ! $url =~ ^https?:// ]] && echo "Usage: $0 -u <https://host[:port]> [-t]" && exit 1
domain=$(python3 -c 'import sys, urllib.parse as u; print(u.urlsplit(sys.argv[1]).hostname or "")' "$url")

source "${SCRIPTPATH}/reconftw.cfg"
[[ $test_mode == true ]] && source "${SCRIPTPATH}/config/test.cfg"

start
recon
