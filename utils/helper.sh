#!/bin/bash
# ============================================================
# Helper Module
# Common reusable functions for CIS Audit Tool
# ============================================================


#  --------- Spinner function-------------------
start_spinner() {
    SPINNER_MSG="$1"
    SPINNER_PID=

    echo -ne "${YELLOW}${SPINNER_MSG} ${RESET}"
    (
        spin='|/-\'
        i=0
        while true; do
            i=$(( (i+1) %4 ))
            printf "\b${spin:$i:1}"
            sleep 0.1
        done
    ) &
    SPINNER_PID=$!
}

stop_spinner() {
    if [[ -n "$SPINNER_PID" ]]; then
        kill "$SPINNER_PID" 2>/dev/null
        wait "$SPINNER_PID" 2>/dev/null
        echo -e "\b${GREEN}done${RESET}"
    fi
}



# ---------- Trim spaces ----------
trim() {
    echo "$1" | xargs
}

# ---------- Safe grep (ignores commented lines) ----------
safe_grep() {
    local key="$1"
    local file="$2"

    grep -E "^[[:space:]]*${key}" "$file" 2>/dev/null | grep -v '^[[:space:]]*#' | head -n 1
}

# ---------- Extract value from key-value file ----------
get_conf_value() {
    local key="$1"
    local file="$2"

    safe_grep "$key" "$file" | awk '{print $2}'
}

# ---------- Check service status ----------
is_service_active() {
    local service="$1"
    systemctl is-active "$service" 2>/dev/null
}

# ---------- Check service enabled ----------
is_service_enabled() {
    local service="$1"
    systemctl is-enabled "$service" 2>/dev/null
}

# ---------- Compare numeric values ----------
compare_numeric() {
    local current="$1"
    local cis="$2"

    if [[ "$current" -le "$cis" ]]; then
        return 0
    else
        return 1
    fi
}

# ---------- Compare string values ----------
compare_string() {
    local current="$1"
    local cis="$2"

    if [[ "$current" == "$cis" ]]; then
        return 0
    else
        return 1
    fi
}

# ---------- Yes/No normalization ----------
normalize_yes_no() {
    case "$(echo "$1" | tr '[:upper:]' '[:lower:]')" in
        yes|y|1|true) echo "yes" ;;
        no|n|0|false) echo "no" ;;
        *) echo "unknown" ;;
    esac
}

# ---------- Check file permission ----------
check_permission() {
    local file="$1"
    stat -c %a "$file" 2>/dev/null
}

# ---------- Check file ownership ----------
check_owner() {
    local file="$1"
    stat -c %U:%G "$file" 2>/dev/null
}

# ---------- Print debug (future use) ----------
debug() {
    if [ "$DEBUG" == "1" ]; then
        echo -e "${BLUE}[DEBUG]${RESET} $1"
    fi
}
