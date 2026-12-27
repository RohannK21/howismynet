#!/usr/bin/env bash
# Colours (only on a real terminal) and messages

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_GREEN=$'\e[32m' C_YELLOW=$'\e[33m' C_RED=$'\e[31m' C_PURPLE=$'\e[35m' C_CYAN=$'\e[36m' C_BOLD=$'\e[1m' C_RESET=$'\e[0m'
else
    C_GREEN="" C_YELLOW="" C_RED="" C_PURPLE="" C_CYAN="" C_BOLD="" C_RESET=""
fi

log_error() { echo "howismynet: $*" >&2; }
log_info()  { echo "$*" >&2; }

divider() { echo "--------------------------------"; }
section() { echo; divider; echo "${C_BOLD}${C_CYAN}$1${C_RESET}"; divider; echo; }
