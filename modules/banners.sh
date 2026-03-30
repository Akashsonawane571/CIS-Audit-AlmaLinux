#!/bin/bash
# ============================================================
# CIS 1.7 – Configure Command Line Warning Banners
# AlmaLinux
# ============================================================

log_section "1.7 Configure Command Line Warning Banners"

# ------------------------------------------------------------
# 1.7.1 Ensure message of the day is configured properly
# ------------------------------------------------------------

if [ -s /etc/motd ]; then
    log_ok "/etc/motd is configured"
    log_control \
    "Ensure message of the day is configured properly" \
    "$MOTD_CONFIGURED" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "/etc/motd is not configured"
    log_control \
    "Ensure message of the day is configured properly" \
    "$MOTD_CONFIGURED" \
    "Empty or Missing" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.7.2 Ensure local login warning banner is configured
# ------------------------------------------------------------

if [ -s /etc/issue ]; then
    log_ok "Local login warning banner is configured"
    log_control \
    "Ensure local login warning banner is configured properly" \
    "$LOCAL_BANNER_CONFIGURED" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "Local login warning banner is not configured"
    log_control \
    "Ensure local login warning banner is configured properly" \
    "$LOCAL_BANNER_CONFIGURED" \
    "Empty or Missing" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.7.3 Ensure remote login warning banner is configured
# ------------------------------------------------------------

if [ -s /etc/issue.net ]; then
    log_ok "Remote login warning banner is configured"
    log_control \
    "Ensure remote login warning banner is configured properly" \
    "$REMOTE_BANNER_CONFIGURED" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "Remote login warning banner is not configured"
    log_control \
    "Ensure remote login warning banner is configured properly" \
    "$REMOTE_BANNER_CONFIGURED" \
    "Empty or Missing" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.7.4 Ensure access to /etc/motd is configured
# ------------------------------------------------------------

MOTD_PERM_CURRENT=$(stat -c %a /etc/motd 2>/dev/null)

check_compliance \
"Ensure access to /etc/motd is configured" \
"$MOTD_PERM" \
"$MOTD_PERM_CURRENT" \
numeric \
le

# ------------------------------------------------------------
# 1.7.5 Ensure access to /etc/issue is configured
# ------------------------------------------------------------

ISSUE_PERM_CURRENT=$(stat -c %a /etc/issue 2>/dev/null)

check_compliance \
"Ensure access to /etc/issue is configured" \
"$ISSUE_PERM" \
"$ISSUE_PERM_CURRENT" \
numeric \
le

# ------------------------------------------------------------
# 1.7.6 Ensure access to /etc/issue.net is configured
# ------------------------------------------------------------

ISSUE_NET_PERM_CURRENT=$(stat -c %a /etc/issue.net 2>/dev/null)

check_compliance \
"Ensure access to /etc/issue.net is configured" \
"$ISSUE_NET_PERM" \
"$ISSUE_NET_PERM_CURRENT" \
numeric \
le
