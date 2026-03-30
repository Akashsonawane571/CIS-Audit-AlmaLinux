#!/bin/bash
# ============================================================
# CIS 5.4 – User Accounts and Environment
# AlmaLinux
# ============================================================

log_section "5.4 User Accounts and Environment"

# ------------------------------------------------------------
# 5.4.1.1 Ensure password expiration is configured
# ------------------------------------------------------------

PASS_MAX_DAYS=$(grep -E "^PASS_MAX_DAYS" /etc/login.defs | awk '{print $2}')

if [[ -n "$PASS_MAX_DAYS" && "$PASS_MAX_DAYS" -le 90 ]]; then
    log_ok "Password expiration is configured"
    log_control \
    "5.4.1.1 Ensure password expiration is configured" \
    "≤ 90 days" \
    "$PASS_MAX_DAYS days" \
    "COMPLIANT"
else
    log_warn "Password expiration is not configured correctly"
    log_control \
    "5.4.1.1 Ensure password expiration is configured" \
    "≤ 90 days" \
    "${PASS_MAX_DAYS:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.4.1.3 Ensure password expiration warning days is configured
# ------------------------------------------------------------

PASS_WARN_AGE=$(grep -E "^PASS_WARN_AGE" /etc/login.defs | awk '{print $2}')

if [[ -n "$PASS_WARN_AGE" && "$PASS_WARN_AGE" -ge 7 ]]; then
    log_ok "Password expiration warning days are configured"
    log_control \
    "5.4.1.3 Ensure password expiration warning days is configured" \
    "≥ 7 days" \
    "$PASS_WARN_AGE days" \
    "COMPLIANT"
else
    log_warn "Password expiration warning days are not configured correctly"
    log_control \
    "5.4.1.3 Ensure password expiration warning days is configured" \
    "≥ 7 days" \
    "${PASS_WARN_AGE:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.4.1.6 Ensure all users last password change date is in the past
# ------------------------------------------------------------

FUTURE_PASS_USERS=$(awk -F: '($3 > systime()/86400){print $1}' /etc/shadow 2>/dev/null)

if [[ -z "$FUTURE_PASS_USERS" ]]; then
    log_ok "All users have last password change dates in the past"
    log_control \
    "5.4.1.6 Ensure all users last password change date is in the past" \
    "No future dates" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Some users have future password change dates"
    log_control \
    "5.4.1.6 Ensure all users last password change date is in the past" \
    "No future dates" \
    "$FUTURE_PASS_USERS" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.4.2.1 Ensure root is the only UID 0 account
# ------------------------------------------------------------

UID0_USERS=$(awk -F: '($3 == 0){print $1}' /etc/passwd)

if [[ "$UID0_USERS" == "root" ]]; then
    log_ok "root is the only UID 0 account"
    log_control \
    "5.4.2.1 Ensure root is the only UID 0 account" \
    "Only root" \
    "root" \
    "COMPLIANT"
else
    log_warn "Multiple UID 0 accounts found"
    log_control \
    "5.4.2.1 Ensure root is the only UID 0 account" \
    "Only root" \
    "$UID0_USERS" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.4.2.5 Ensure root path integrity
# ------------------------------------------------------------

ROOT_PATH_ISSUES=$(echo "$PATH" | tr ':' '\n' | awk '
    $0=="." || $0=="" {print "Invalid entry: "$0}
')

if [[ -z "$ROOT_PATH_ISSUES" ]]; then
    log_ok "Root PATH integrity is maintained"
    log_control \
    "5.4.2.5 Ensure root path integrity" \
    "No insecure entries" \
    "Clean PATH" \
    "COMPLIANT"
else
    log_warn "Root PATH integrity issues found"
    log_control \
    "5.4.2.5 Ensure root path integrity" \
    "No insecure entries" \
    "$ROOT_PATH_ISSUES" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.4.2.7 Ensure system accounts do not have a valid login shell
# ------------------------------------------------------------

BAD_SYSTEM_ACCOUNTS=$(awk -F: '($3 < 1000 && $7 !~ /(nologin|false)/){print $1":"$7}' /etc/passwd)

if [[ -z "$BAD_SYSTEM_ACCOUNTS" ]]; then
    log_ok "System accounts do not have valid login shells"
    log_control \
    "5.4.2.7 Ensure system accounts do not have a valid login shell" \
    "No login shells" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Some system accounts have valid login shells"
    log_control \
    "5.4.2.7 Ensure system accounts do not have a valid login shell" \
    "No login shells" \
    "$BAD_SYSTEM_ACCOUNTS" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.4.3.2 Ensure default user shell timeout is configured
# ------------------------------------------------------------

TMOUT_VAL=$(grep -R "TMOUT=" /etc/profile /etc/profile.d/*.sh 2>/dev/null | grep -v "#" | awk -F= '{print $2}' | head -1)

if [[ -n "$TMOUT_VAL" && "$TMOUT_VAL" -le 900 ]]; then
    log_ok "Default user shell timeout is configured"
    log_control \
    "5.4.3.2 Ensure default user shell timeout is configured" \
    "≤ 900 seconds" \
    "$TMOUT_VAL seconds" \
    "COMPLIANT"
else
    log_warn "Default user shell timeout is not configured correctly"
    log_control \
    "5.4.3.2 Ensure default user shell timeout is configured" \
    "≤ 900 seconds" \
    "${TMOUT_VAL:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.4.3.3 Ensure default user umask is configured
# ------------------------------------------------------------

UMASK_VAL=$(grep -R "umask" /etc/profile /etc/profile.d/*.sh 2>/dev/null | grep -v "#" | awk '{print $2}' | head -1)

if [[ "$UMASK_VAL" == "027" || "$UMASK_VAL" == "077" ]]; then
    log_ok "Default user umask is configured"
    log_control \
    "5.4.3.3 Ensure default user umask is configured" \
    "027 or 077" \
    "$UMASK_VAL" \
    "COMPLIANT"
else
    log_warn "Default user umask is not configured correctly"
    log_control \
    "5.4.3.3 Ensure default user umask is configured" \
    "027 or 077" \
    "${UMASK_VAL:-Not set}" \
    "NON-COMPLIANT"
fi
