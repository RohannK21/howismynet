#!/usr/bin/env bash
# System-wide installer. Works from the unzipped folder or through curl:
#   sudo ./install.sh
#   curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/howismynet/main/install.sh | sudo bash
set -euo pipefail

main() {
    local repo="${HOWISMYNET_REPO:-YOUR_USERNAME/howismynet}"
    local app=/opt/howismynet bin=/usr/local/bin src="" tmp

    [[ $(uname -s) == Linux ]] || { echo "Only Linux (including WSL) is supported." >&2; exit 1; }
    [[ $(id -u) -eq 0 ]] || { echo "Please run the installer with sudo." >&2; exit 1; }

    # Use the local files if the installer sits next to them
    if [[ -n ${BASH_SOURCE[0]:-} && -f $(dirname "${BASH_SOURCE[0]}")/bin/howismynet ]]; then
        src=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
    else
        tmp=$(mktemp -d)
        trap "rm -rf '$tmp'" EXIT
        echo "Downloading howismynet..."
        curl -fsSL "https://github.com/$repo/archive/refs/heads/main.tar.gz" -o "$tmp/src.tar.gz"
        tar -xzf "$tmp/src.tar.gz" -C "$tmp" --strip-components=1
        src=$tmp
    fi

    rm -rf "$app/bin" "$app/modules" "$app/utils"
    mkdir -p "$app" "$bin"
    cp -r "$src/bin" "$src/modules" "$src/utils" "$src/README.md" "$app/"
    chmod -R a+rX,go-w "$app"
    chmod 755 "$app/bin/howismynet"
    ln -sf "$app/bin/howismynet" "$bin/howismynet"
    echo "Installed for all users. Try: howismynet"
}

main "$@"
