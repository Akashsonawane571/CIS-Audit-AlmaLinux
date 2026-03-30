#!/bin/bash
# ============================================================
# CIS 4.1 – Configure a Firewall Utility
# AlmaLinux
# ============================================================

log_section "4.1 Configure a Firewall Utility"

# ------------------------------------------------------------
# Detect firewall utilities
# ------------------------------------------------------------

FIREWALLD_INSTALLED=false
NFTABLES_INSTALLED=false

rpm -q firewalld &>/dev/null && FIREWALLD_INSTALLED=true
rpm -q nftables &>/dev/null && NFTABLES_INSTALLED=true

FIREWALLD_ACTIVE=$(systemctl is-active firewalld 2>/dev/null)
NFTABLES_ACTIVE=$(systemctl is-active nftables 2>/dev/null)

# ------------------------------------------------------------
# 4.1.1 Ensure nftables is installed
# ------------------------------------------------------------

if $NFTABLES_INSTALLED; then
    log_ok "nftables is installed"
    log_control \
    "4.1.1 Ensure nftables is installed" \
    "Installed" \
    "Installed" \
    "COMPLIANT"
else
    log_warn "nftables is not installed"
    log_control \
    "4.1.1 Ensure nftables is installed" \
    "Installed" \
    "Not installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 4.1.2 Ensure a single firewall configuration utility is in use
# ------------------------------------------------------------

if [[ "$FIREWALLD_ACTIVE" == "active" && "$NFTABLES_ACTIVE" == "active" ]]; then
    log_warn "Multiple firewall utilities are active"
    log_control \
    "4.1.2 Ensure a single firewall configuration utility is in use" \
    "Only one active firewall utility" \
    "firewalld + nftables both active" \
    "NON-COMPLIANT"

elif [[ "$FIREWALLD_ACTIVE" == "active" ]]; then
    log_ok "firewalld is the active firewall utility"
    log_control \
    "4.1.2 Ensure a single firewall configuration utility is in use" \
    "Single firewall utility" \
    "firewalld active" \
    "COMPLIANT"

elif [[ "$NFTABLES_ACTIVE" == "active" ]]; then
    log_ok "nftables is the active firewall utility"
    log_control \
    "4.1.2 Ensure a single firewall configuration utility is in use" \
    "Single firewall utility" \
    "nftables active" \
    "COMPLIANT"

else
    log_warn "No active firewall utility detected"
    log_control \
    "4.1.2 Ensure a single firewall configuration utility is in use" \
    "Single firewall utility" \
    "None active" \
    "NON-COMPLIANT"
fi
