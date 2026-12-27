#!/usr/bin/env bash
# Shared helpers and defaults

VERSION="1.0"
PING_TARGETS=(1.1.1.1 8.8.8.8)
DNS_TARGETS=(google.com cloudflare.com)
HTTPS_TARGETS=(https://www.google.com/generate_204 https://cp.cloudflare.com/generate_204)

# Set by the checks, read by later checks and the reporter
IFACE=""
GATEWAY=""
ICMP_OK=0
TCP_OK=0
HTTPS_OK=0

have() { command -v "$1" >/dev/null 2>&1; }

ping_ok() { ping -c 3 -W 2 "$1" >/dev/null 2>&1; }

tcp_ok() { timeout 4 bash -c "exec 3<>/dev/tcp/$1/$2" >/dev/null 2>&1; }
