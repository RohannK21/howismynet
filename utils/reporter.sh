#!/usr/bin/env bash
# Collects results and prints the diagnosis

STEP=0
FAILS=0
WARNS=0
CRITICAL=0
ISSUES=()

table_rule() { echo "+----+-------------------------+--------+"; }

header() {
    echo
    echo "${C_BOLD}${C_CYAN}$1${C_RESET}"
    echo
    table_rule
    printf '| %-2s | %-23s | %-6s |\n' "#" "Check" "Status"
    table_rule
}

# result "Name" PASS|WARN|FAIL|SKIP
result() {
    local colour="$C_GREEN"
    case "$2" in
        WARN|SKIP) colour="$C_YELLOW" ;;
        FAIL)      colour="$C_RED" ;;
    esac
    [[ $2 == WARN ]] && WARNS=$((WARNS + 1))
    [[ $2 == FAIL ]] && FAILS=$((FAILS + 1))
    STEP=$((STEP + 1))
    printf '| %-2s | %-23s | %s%-6s%s |\n' "$STEP" "$1" "$colour" "$2" "$C_RESET"
}

run_check() {
    if (( FAILS )); then
        result "$2" SKIP
    else
        "$1"
    fi
}

# issue Warning|Error "message" "cause;cause" "action"
issue() { ISSUES+=("$1|$2|$3|$4"); }

overall_status() {
    if (( CRITICAL )); then echo "DOWN"
    elif (( FAILS )); then echo "DEGRADED"
    else echo "OPERATIONAL"
    fi
}

# print_issue Warning|Error "message" "cause;cause" "solution"
print_issue() {
    local c list
    local colour="$C_YELLOW"
    [[ $1 == Error ]] && colour="$C_RED"
    printf '\n%s%s:%s\n%s\n\nLikely causes:\n' "$colour" "$1" "$C_RESET" "$2"
    IFS=';' read -ra list <<< "$3"
    for c in "${list[@]}"; do echo "- $c"; done
    printf '\nProbable solution:\n%s\n' "$4"
}

diagnosis() {
    local entry level message causes action
    table_rule
    section "DIAGNOSIS"

    if (( HTTPS_OK || ICMP_OK || TCP_OK )); then
        echo "Internet connectivity: AVAILABLE"
    else
        echo "Internet connectivity: UNAVAILABLE"
    fi

    if (( ${#ISSUES[@]} == 0 )); then
        echo
        echo "No problems found."
    else
        for entry in "${ISSUES[@]}"; do
            IFS='|' read -r level message causes action <<< "$entry"
            print_issue "$level" "$message" "$causes" "$action"
        done
    fi

    echo
    divider
    local shade="$C_GREEN"
    case "$(overall_status)" in DEGRADED) shade="$C_YELLOW" ;; DOWN) shade="$C_RED" ;; esac
    echo "${C_BOLD}${shade}Overall Status: $(overall_status)${C_RESET}"
    divider
}

final_review() {
    local entry level message causes action download_estimate="" issue_count=0
    if (( ! HTTPS_OK && ! ICMP_OK && ! TCP_OK )); then
        echo
        section "FINAL REVIEW"
        echo "yup you can blame the internet this time and not your skill to code :( "
        echo
        echo "try.."
        for entry in "${ISSUES[@]}"; do
            IFS='|' read -r level message causes action <<< "$entry"
            [[ -n $action ]] || continue
            printf -- "- %s\n" "$action"
        done
        return
    fi

    echo
    section "WHAT YOU CAN DO & FINAL REVIEW"
    echo "Internet connectivity is available. Overall status: $(overall_status)."
    for entry in "${ISSUES[@]}"; do
        IFS='|' read -r level message causes action <<< "$entry"
        printf '%s: %s\nRecommended action: %s\n' "$level" "$message" "$action"
        issue_count=$((issue_count + 1))
    done
    if (( ! issue_count )); then
        echo "Network checks found no issues."
    fi

    if (( SPEED_DONE )); then
        echo
        echo "Experience estimates:"
        print_verdicts
        download_estimate=$(download_time_1gb "$SPEED_DOWN")
        printf '\n1 GB download: about %s at %.2f Mbps (idealized; overhead may add time).\n' \
            "$download_estimate" "$SPEED_DOWN"
        if (( ${#BAD[@]} )); then
            printf 'Expect compromises with: %s.\n' "$(join_list "${BAD[@]}")"
        elif (( ${#FAIR[@]} )); then
            printf 'Usable, with some limits for: %s.\n' "$(join_list "${FAIR[@]}")"
        else
            echo "The measured speed looks good for the listed everyday uses."
        fi
        speed_joke "$SPEED_DOWN"
    fi
}

internet_joke() {
    local jokes=(
        "Internet works. The speed test remains an unsolved mystery, as nature intended."
        "You skipped the speed test. Your router appreciates not being perceived."
        "The internet is up. We have chosen not to ask it any follow-up questions."
        "Connection confirmed. The loading wheel can return to its other job: emotional support."
    )
    echo "${jokes[RANDOM % ${#jokes[@]}]}"
}

exit_code() {
    case "$(overall_status)" in
        OPERATIONAL) return 0 ;;
        DEGRADED)    return 1 ;;
        *)           return 2 ;;
    esac
}
