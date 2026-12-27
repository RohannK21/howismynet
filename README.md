# howismynet

Simple network diagnostics for Linux and WSL.

## Install
```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/howismynet/main/install.sh | sudo bash
```

## Use
```bash
howismynet
```
It runs six checks in order. At the first failed check, remaining checks are
marked SKIP so you can fix the earliest problem first. When internet
connectivity is available, it offers an optional speed test. Accepting prints
the measured results, experience estimates, an idealized 1 GB download time,
and a short built-in joke selected for the measured speed. Declining prints
only a brief connection joke. When offline, it prints recovery steps instead.
Speed-test results color download and upload speeds red below 2 Mbps, yellow
from 2 to below 11 Mbps, green from 11 through 25 Mbps, and purple above 25 Mbps.

## Run without installing
```bash
./bin/howismynet
```

## Uninstall
```bash
sudo rm -rf /opt/howismynet /usr/local/bin/howismynet
rm -rf ~/.local/share/howismynet
```
