#!/usr/bin/env bash
# Optional speed test using the official Ookla Speedtest CLI

OOKLA_VERSION="1.2.0"
OOKLA_BIN=""
SPEED_DONE=0
SPEED_ASKED=0
SPEED_DOWN=""
SPEED_UP=""
SPEED_PING=""
SPEED_JITTER=""

# speed_error "message" "cause;cause" "solution"
speed_error() { print_issue Error "$1" "$2" "$3"; return 1; }

find_ookla() {
    local candidate
    for candidate in "$DATA_DIR/vendor/speedtest" "$(command -v speedtest)"; do
        # The unrelated Python speedtest-cli also installs a "speedtest" command
        if [[ -x $candidate ]] && "$candidate" --version 2>/dev/null | grep -q Ookla; then
            OOKLA_BIN="$candidate"
            return 0
        fi
    done
    return 1
}

install_ookla() {
    local arch tmp
    case "$(uname -m)" in
        x86_64)        arch=x86_64 ;;
        aarch64|arm64) arch=aarch64 ;;
        armv7l)        arch=armhf ;;
        armv6l)        arch=armel ;;
        i386|i686)     arch=i386 ;;
        *) return 1 ;;
    esac
    echo "Downloading Ookla Speedtest CLI (first run only)..."
    tmp=$(mktemp -d) || return 1
    if curl -fsSL --max-time 60 "https://install.speedtest.net/app/cli/ookla-speedtest-${OOKLA_VERSION}-linux-${arch}.tgz" -o "$tmp/s.tgz" &&
       tar -xzf "$tmp/s.tgz" -C "$tmp" speedtest; then
        mkdir -p "$DATA_DIR/vendor" && mv "$tmp/speedtest" "$DATA_DIR/vendor/speedtest"
    fi
    rm -rf "$tmp"
    find_ookla
}

# row "Metric" "Value" colour
row()  { printf '| %-10s | %s%14s%s |\n' "$1" "${3:-}" "$2" "${3:+$C_RESET}"; }
rule() { echo "+------------+----------------+"; }

# Red <2 Mbps, yellow 2-<11, green 11-25, purple >25
speed_colour() {
    if awk -v a="$1" 'BEGIN{exit !(a>25)}'; then echo "$C_PURPLE"
    elif at_least "$1" 11; then echo "$C_GREEN"
    elif at_least "$1" 2; then echo "$C_YELLOW"
    else echo "$C_RED"
    fi
}

# delay_colour VALUE excellent good fair   (lower is better)
delay_colour() {
    if below "$1" "$2"; then echo "$C_PURPLE"
    elif below "$1" "$3"; then echo "$C_GREEN"
    elif below "$1" "$4"; then echo "$C_YELLOW"
    else echo "$C_RED"
    fi
}

# Bar that fills left to right while process $1 runs (time-based estimate)
loading_bar() {
    local pid=$1 width=30 step=0 expected=150 fill pct bar gap
    [[ -t 1 ]] || { echo "Running speed test..."; return; }
    while kill -0 "$pid" 2>/dev/null; do
        pct=$((step * 100 / expected))
        (( pct > 95 )) && pct=95
        fill=$((pct * width / 100))
        printf -v bar '%*s' "$fill" ''
        printf -v gap '%*s' "$((width - fill))" ''
        printf '\rTesting speed [%s%s%s%s] %3d%%' "$C_YELLOW" "${bar// /#}" "$C_RESET" "${gap// /-}" "$pct"
        step=$((step + 1))
        sleep 0.2
    done
    printf -v bar '%*s' "$width" ''
    printf '\rTesting speed [%s%s%s] done \n' "$C_GREEN" "${bar// /#}" "$C_RESET"
}

# at_least VALUE LIMIT  /  below VALUE LIMIT
at_least() { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a>=b)}'; }
below()    { awk -v a="$1" -v b="$2" 'BEGIN{exit !(a<b)}'; }

# Fills GOOD, FAIR, BAD with experience estimates
verdict() {
    case $2 in
        good) GOOD+=("$1") ;;
        fair) FAIR+=("$1") ;;
        *)    BAD+=("$1") ;;
    esac
}

join_list() { local IFS=,; local s="$*"; echo "${s//,/, }"; }

print_verdicts() {
    local activity word colour
    printf '%-20s %s\n' "Experience" "Estimate"
    for activity in "${GOOD[@]}"; do
        word="YES"; colour="$C_GREEN"
        printf '  %-20s %s %s%s\n' "$activity" "$colour" "$word" "$C_RESET"
    done
    for activity in "${FAIR[@]}"; do
        word="OKAY"; colour="$C_YELLOW"
        printf '  %-20s %s %s%s\n' "$activity" "$colour" "$word" "$C_RESET"
    done
    for activity in "${BAD[@]}"; do
        word="NO"; colour="$C_RED"
        printf '  %-20s %s %s%s\n' "$activity" "$colour" "$word" "$C_RESET"
    done
}

download_time_1gb() {
    awk -v d="$1" 'BEGIN {
        if (d <= 0) { print "not estimable"; exit }
        seconds = 8000 / d
        if (seconds < 60) printf "%.0f seconds", seconds
        else if (seconds < 3600) printf "%.1f minutes", seconds / 60
        else printf "%.1f hours", seconds / 3600
    }'
}

# Dark jokes, picked by download speed
GOOD_JOKES=(
    "Your internet is fast. Now the only thing buffering is your life."
    "Downloads finish instantly. Your to-do list remains immortal."
    "Speed: elite. Use: watching strangers organise their fridges."
    "No lag left to blame. That defeat was entirely yours."
    "Your router is thriving. Your sleep schedule has no survivors."
    "Fast enough to read bad news before it finishes happening to you."
    "Stonks. Pity your bank balance never got the update."
    "You can open 60 tabs at once. None of them will bring you peace."
    "The loading circle is dead. You barely even mourned."
    "This is fine. No, really. Suspicious. Something else will break."
    "Fast internet. Now you can be disappointed in 4K."
    "Your ping is tiny. So is the list of people who messaged you."
    "Gigabit speed, and you still reread that one dry reply."
    "Everything loads instantly, except your career."
    "Your Wi-Fi has a bright future. It asked not to be linked to yours."
)
MID_JOKES=(
    "Not dead, not alive. Your router is Schrodinger's box with blinking lights."
    "It works, in the way a haunted lift works."
    "HD, says the menu. Potato, says the screen."
    "Your video call froze on your worst face. It lives there now."
    "Speed: mid. It peaked in the advertisement."
    "Fast enough to send the angry email, too slow to unsend it."
    "Your packets arrive eventually, like regret."
    "Task failed successfully: the page loaded without any images."
    "One more device joins the Wi-Fi and the hunger games begin."
    "The buffer wheel has seen things. Mostly your patient little face."
    "Your router is your emotional support brick. Support is intermittent."
    "Like your motivation: technically present, mostly buffering."
    "Good enough to work from home. Tragically, your boss knows."
    "Your connection is how your group chat treats you: delayed."
    "Half speed, full price. Capitalism sends its regards."
)
BAD_JOKES=(
    "Your internet has flatlined. The router lights are just the vigil."
    "Pigeons have filed a complaint about being compared to this."
    "Loading... your grandchildren will love this video."
    "The download says 3 days remaining. So does your will to wait."
    "Press F for your bandwidth. It will arrive next Tuesday."
    "This connection was not lost. It left, and it took the memes."
    "You are not offline. That would at least offer closure."
    "Your ISP thanks you for your payment and your sacrifice."
    "Dial-up called from the grave. It wants to know if you're okay."
    "Error 404: internet not found. Search party also buffering."
    "Even your emotional support router has stopped pretending."
    "Your connection ghosted you. Honestly, it lasted longer than most."
    "Here lies your bandwidth. Nobody came. The invite never loaded."
    "The void stared back, then timed out."
    "Your ISP calls this service. Historians will call it a hostage situation."
)

# speed_joke DOWNLOAD_MBPS: good >=25, somewhat 5 to <25, bad <5
# Prints one random joke inside a pink box
speed_joke() {
    local -a pool
    local width=56 pink="" line edge
    if at_least "$1" 25; then pool=("${GOOD_JOKES[@]}")
    elif at_least "$1" 5; then pool=("${MID_JOKES[@]}")
    else pool=("${BAD_JOKES[@]}")
    fi
    # Stay plain when the program has colours turned off
    [[ -n ${C_RESET:-} ]] && pink=$'\e[38;5;213m'
    printf -v edge '%*s' "$((width + 2))" ''
    edge="+${edge// /-}+"

    echo "$pink$edge"
    while IFS= read -r line || [[ -n $line ]]; do
        printf '| %-*s |\n' "$width" "${line% }"
    done < <(fold -s -w "$width" <<< "${pool[RANDOM % ${#pool[@]}]}")
    echo "$edge${C_RESET:-}"
}

speed_review() {
    local down=$1 up=$2 ping=$3 jitter=$4 r
    GOOD=() FAIR=() BAD=()

    r=poor; at_least "$down" 1 && r=fair; at_least "$down" 5 && r=good
    verdict "Web browsing" $r
    r=poor; at_least "$down" 3 && r=fair; at_least "$down" 10 && r=good
    verdict "HD streaming" $r
    r=poor; at_least "$down" 15 && r=fair; at_least "$down" 25 && r=good
    verdict "4K streaming" $r
    r=poor
    at_least "$down" 1.5 && at_least "$up" 1.5 && below "$ping" 300 && r=fair
    at_least "$down" 4 && at_least "$up" 4 && below "$ping" 150 && below "$jitter" 30 && r=good
    verdict "Video calls" $r
    r=poor
    at_least "$down" 3 && below "$ping" 100 && below "$jitter" 30 && r=fair
    at_least "$down" 5 && below "$ping" 50 && below "$jitter" 10 && r=good
    verdict "Online gaming" $r
    r=poor; at_least "$up" 5 && r=fair; at_least "$up" 20 && r=good
    verdict "Large uploads" $r
}

run_speedtest() {
    if ! find_ookla && ! install_ookla; then
        speed_error "Could not install the Ookla Speedtest CLI." \
            "No internet or DNS failure;Download site blocked;No disk space;Unsupported CPU" \
            "Fix the errors above, or install it from https://www.speedtest.net/apps/cli"
        return 1
    fi

    local out ping_obj down up latency jitter tmp pid status
    tmp=$(mktemp) || return 1
    timeout 120 "$OOKLA_BIN" --accept-license --accept-gdpr -f json >"$tmp" 2>&1 &
    pid=$!
    trap 'kill "$pid" 2>/dev/null; rm -f "$tmp"; echo; exit 130' INT TERM
    loading_bar "$pid"
    wait "$pid"; status=$?
    trap - INT TERM
    out=$(<"$tmp"); rm -f "$tmp"

    if (( status )); then
        speed_error "The speed test did not finish." \
            "Connection dropped;Firewall or VPN blocking the test;Test server busy or too many requests" \
            "Disconnect any VPN, wait a few minutes and run howismynet again."
        echo "Ookla said: $(tail -n1 <<< "$out" | cut -c1-200)"
        return 1
    fi

    ping_obj=$(grep -oE '"ping":\{[^}]*\}' <<< "$out")
    latency=$(grep -oE '"latency":[0-9.]+' <<< "$ping_obj" | cut -d: -f2)
    jitter=$(grep -oE '"jitter":[0-9.]+' <<< "$ping_obj" | cut -d: -f2)
    down=$(grep -oE '"download":\{"bandwidth":[0-9]+' <<< "$out" | grep -oE '[0-9]+$')
    up=$(grep -oE '"upload":\{"bandwidth":[0-9]+' <<< "$out" | grep -oE '[0-9]+$')

    if [[ -z $down || -z $up || -z $latency || -z $jitter ]]; then
        speed_error "The speed test returned incomplete results." \
            "Test interrupted;Unstable connection;Unexpected CLI version" \
            "Run howismynet again."
        return 1
    fi

    # Ookla reports bytes per second
    down=$(awk -v b="$down" 'BEGIN{printf "%.2f", b*8/1000000}')
    up=$(awk -v b="$up" 'BEGIN{printf "%.2f", b*8/1000000}')
    SPEED_DOWN=$down
    SPEED_UP=$up
    SPEED_PING=$latency
    SPEED_JITTER=$jitter

    echo
    rule; row "Metric" "Result"; rule
    row "Download" "$down Mbps"  "$(speed_colour "$down")"
    row "Upload"   "$up Mbps"    "$(speed_colour "$up")"
    row "Ping"     "$latency ms" "$(delay_colour "$latency" 20 60 150)"
    row "Jitter"   "$jitter ms"  "$(delay_colour "$jitter" 5 15 30)"
    rule

    speed_review "$down" "$up" "$latency" "$jitter"
}

offer_speedtest() {
    [[ -t 0 ]] || return 0
    local answer
    echo
    echo "The speed test uses Ookla (personal use). Answering y accepts their terms:"
    echo "https://www.speedtest.net/about/eula  https://www.speedtest.net/about/privacy"
    read -rp "Run a speed test? [y/N] " answer
    if [[ $answer == [yY]* ]]; then
        SPEED_ASKED=1
        run_speedtest && SPEED_DONE=1
    fi
}