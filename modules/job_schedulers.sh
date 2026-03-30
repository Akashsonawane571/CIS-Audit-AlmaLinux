#!/bin/bash
# ============================================================
# CIS 2.4 – Job Schedulers
# AlmaLinux
# ============================================================

log_section "2.4 Job Schedulers"

# ------------------------------------------------------------
# 2.4.1.1 Ensure cron daemon is enabled and active
# ------------------------------------------------------------

if systemctl is-enabled crond &>/dev/null && systemctl is-active crond &>/dev/null; then
    log_ok "cron daemon is enabled and active"
    log_control \
    "2.4.1.1 Ensure cron daemon is enabled and active" \
    "Enabled and active" \
    "Enabled and active" \
    "COMPLIANT"
else
    log_warn "cron daemon is not enabled or not active"
    log_control \
    "2.4.1.1 Ensure cron daemon is enabled and active" \
    "Enabled and active" \
    "Not enabled or inactive" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# Helper function to check permissions
# ------------------------------------------------------------

check_perm() {
    local FILE="$1"
    local CIS_ID="$2"
    local DESC="$3"
    local REQ_PERM="$4"

    if [ -e "$FILE" ]; then
        PERM=$(stat -c %a "$FILE")
        OWNER=$(stat -c %U "$FILE")
        GROUP=$(stat -c %G "$FILE")

        if [[ "$OWNER" == "root" && "$GROUP" == "root" && "$PERM" == "$REQ_PERM" ]]; then
            log_ok "$FILE permissions are secure"
            log_control \
            "$CIS_ID $DESC" \
            "root:root $REQ_PERM" \
            "$OWNER:$GROUP $PERM" \
            "COMPLIANT"
        else
            log_warn "$FILE permissions are not secure"
            log_control \
            "$CIS_ID $DESC" \
            "root:root $REQ_PERM" \
            "$OWNER:$GROUP $PERM" \
            "NON-COMPLIANT"
        fi
    else
        log_warn "$FILE does not exist"
        log_control \
        "$CIS_ID $DESC" \
        "Exists with root:root $REQ_PERM" \
        "File not found" \
        "NON-COMPLIANT"
    fi
}

# ------------------------------------------------------------
# 2.4.1.x Cron file and directory permissions
# ------------------------------------------------------------

check_perm "/etc/crontab"       "2.4.1.2" "Ensure permissions on /etc/crontab are configured" 600
check_perm "/etc/cron.hourly"  "2.4.1.3" "Ensure permissions on /etc/cron.hourly are configured" 700
check_perm "/etc/cron.daily"   "2.4.1.4" "Ensure permissions on /etc/cron.daily are configured" 700
check_perm "/etc/cron.weekly"  "2.4.1.5" "Ensure permissions on /etc/cron.weekly are configured" 700
check_perm "/etc/cron.monthly" "2.4.1.6" "Ensure permissions on /etc/cron.monthly are configured" 700
check_perm "/etc/cron.d"       "2.4.1.7" "Ensure permissions on /etc/cron.d are configured" 700

# ------------------------------------------------------------
# 2.4.1.8 Ensure crontab is restricted to authorized users
# ------------------------------------------------------------

if [ -f /etc/cron.allow ] && [ ! -f /etc/cron.deny ]; then
    log_ok "crontab access is restricted to authorized users"
    log_control \
    "2.4.1.8 Ensure crontab is restricted to authorized users" \
    "cron.allow present and cron.deny absent" \
    "Correct configuration" \
    "COMPLIANT"
else
    log_warn "crontab access is not properly restricted"
    log_control \
    "2.4.1.8 Ensure crontab is restricted to authorized users" \
    "cron.allow present and cron.deny absent" \
    "Incorrect configuration" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 2.4.2.1 Ensure at is restricted to authorized users
# ------------------------------------------------------------

if [ -f /etc/at.allow ] && [ ! -f /etc/at.deny ]; then
    log_ok "at access is restricted to authorized users"
    log_control \
    "2.4.2.1 Ensure at is restricted to authorized users" \
    "at.allow present and at.deny absent" \
    "Correct configuration" \
    "COMPLIANT"
else
    log_warn "at access is not properly restricted"
    log_control \
    "2.4.2.1 Ensure at is restricted to authorized users" \
    "at.allow present and at.deny absent" \
    "Incorrect configuration" \
    "NON-COMPLIANT"
fi
