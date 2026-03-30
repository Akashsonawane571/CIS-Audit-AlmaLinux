#!/bin/bash
# ============================================================
# CIS 6.1 – Configure Integrity Checking (AIDE)
# AlmaLinux
# ============================================================

log_section "6.1 Configure Integrity Checking (AIDE)"

# ------------------------------------------------------------
# 6.1.1 Ensure AIDE is installed
# ------------------------------------------------------------

if rpm -q aide &>/dev/null; then
    log_ok "AIDE package is installed"
    log_control \
    "6.1.1 Ensure AIDE is installed" \
    "Installed" \
    "Installed" \
    "COMPLIANT"
else
    log_warn "AIDE package is not installed"
    log_control \
    "6.1.1 Ensure AIDE is installed" \
    "Installed" \
    "Not installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.1.2 Ensure filesystem integrity is regularly checked
# ------------------------------------------------------------

AIDE_CRON=$(grep -R "aide" /etc/cron.* /etc/crontab 2>/dev/null)

if [[ -n "$AIDE_CRON" ]]; then
    log_ok "AIDE scheduled integrity check found"
    log_control \
    "6.1.2 Ensure filesystem integrity is regularly checked" \
    "Scheduled check present" \
    "Cron job found" \
    "COMPLIANT"
else
    log_warn "AIDE scheduled integrity check not found"
    log_control \
    "6.1.2 Ensure filesystem integrity is regularly checked" \
    "Scheduled check present" \
    "No cron job found" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.1.3 Ensure cryptographic mechanisms protect audit tools
# ------------------------------------------------------------

AIDE_CONF="/etc/aide.conf"

if [[ -f "$AIDE_CONF" ]]; then
    HASH_CHECK=$(grep -E "sha512|sha256" "$AIDE_CONF")

    if [[ -n "$HASH_CHECK" ]]; then
        log_ok "AIDE uses cryptographic hash functions"
        log_control \
        "6.1.3 Ensure cryptographic mechanisms protect audit tools" \
        "Strong hashing configured" \
        "Hash rules present" \
        "COMPLIANT"
    else
        log_warn "AIDE hashing rules not found"
        log_control \
        "6.1.3 Ensure cryptographic mechanisms protect audit tools" \
        "Strong hashing configured" \
        "No hashing rules found" \
        "NON-COMPLIANT"
    fi
else
    log_warn "AIDE configuration file not found"
    log_control \
    "6.1.3 Ensure cryptographic mechanisms protect audit tools" \
    "AIDE config present" \
    "Missing" \
    "NON-COMPLIANT"
fi
