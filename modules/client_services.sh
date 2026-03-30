#!/bin/bash
# ============================================================
# CIS 2.2 – Configure Client Services
# AlmaLinux
# ============================================================

log_section "2.2 Configure Client Services"

# Helper function to check client package not installed
check_client_not_installed() {
    local PACKAGE="$1"
    local CIS_ID="$2"
    local DESC="$3"

    if rpm -q "$PACKAGE" &>/dev/null; then
        log_warn "$PACKAGE client is installed"
        log_control \
        "$CIS_ID $DESC" \
        "Not installed" \
        "Installed" \
        "NON-COMPLIANT"
    else
        log_ok "$PACKAGE client is not installed"
        log_control \
        "$CIS_ID $DESC" \
        "Not installed" \
        "Not installed" \
        "COMPLIANT"
    fi
}

# ------------------------------------------------------------
# 2.2.x Client Services Checks
# ------------------------------------------------------------

check_client_not_installed "ftp"     "2.2.1" "Ensure ftp client is not installed"
check_client_not_installed "openldap-clients" "2.2.2" "Ensure ldap client is not installed"
check_client_not_installed "ypbind"  "2.2.3" "Ensure nis client is not installed"
check_client_not_installed "telnet"  "2.2.4" "Ensure telnet client is not installed"
check_client_not_installed "tftp"    "2.2.5" "Ensure tftp client is not installed"
