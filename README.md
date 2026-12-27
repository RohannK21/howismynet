# howismynet

**Is your internet okay? Run one command and find out.**
howismynet is a Linux command-line tool that checks your network and explains the result in plain words as it's inefficient to run multiple network commands to know why the internet is not working rather than accepting there's some issue in your code :D

## Why howismynet?
Checking a network often means installing several tools and reading raw numbers. howismynet keeps it simple:
- **No configuration.** No accounts, API keys or config files.
- **Quick install.** Clone and run one script.
- **Plain answers.** It tells you whether you can stream, game or make calls.
- **Lightweight.** No AI model to download.

## Install
 
**One command with curl:**
```bash
curl -fsSL https://github.com/RohannK21/howismynet/archive/refs/heads/main.tar.gz | tar -xz && cd howismynet-main && sudo ./install.sh
```
 
**Or clone it:**
```bash
git clone https://github.com/RohannK21/howismynet
cd howismynet
sudo ./install.sh
```
Then run:
```bash
howismynet
```

The speed test is optional. The first time you accept it, the Ookla Speedtest CLI is downloaded if you don't already have it.

## Speed test metrics
| Metric | What it means | Purple (excellent) | Green (good) | Yellow (fair) | Red (poor) |
|---|---|---|---|---|---|
| Download | How fast you receive data | above 25 Mbps | 11 to 25 | 2 to under 11 | under 2 |
| Upload | How fast you send data | above 25 Mbps | 11 to 25 | 2 to under 11 | under 2 |
| Ping | Response delay | under 20 ms | 20 to under 60 | 60 to under 150 | 150 or more |
| Jitter | How much the delay varies | under 5 ms | 5 to under 15 | 15 to under 30 | 30 or more |

## What can you do with your connection?
Speeds are in Mbps, ping and jitter in ms. Anything below "OKAY" shows **NO**.

| Activity | YES | OKAY |
|---|---|---|
| Web browsing | download ≥ 5 | download ≥ 1 |
| HD streaming | download ≥ 10 | download ≥ 3 |
| 4K streaming | download ≥ 25 | download ≥ 15 |
| Video calls | download and upload ≥ 4, ping < 150, jitter < 30 | download and upload ≥ 1.5, ping < 300 |
| Online gaming | download ≥ 5, ping < 50, jitter < 10 | download ≥ 3, ping < 100, jitter < 30 |
| Large uploads | upload ≥ 20 | upload ≥ 5 |

### One liners review just for fun >.<

If you liked it and think it's helpful, a star would be appreciated :)

## Terms
The speed test uses [Ookla Speedtest CLI](https://www.speedtest.net/apps/cli) for personal use. See Ookla's [terms](https://www.speedtest.net/about/eula) and [privacy policy](https://www.speedtest.net/about/privacy).
