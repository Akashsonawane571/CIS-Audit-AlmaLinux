#!/bin/bash
# ============================================================
# CIS 4.2 – Configure FirewallD
# AlmaLinux
# ============================================================

log_section "4.2 Configure FirewallD"

# ------------------------------------------------------------
# Check if firewalld is installed and active
# ------------------------------------------------------------

if ! rpm -q firewalld &>/dev/null; then
    log_info "firewalld is not installed – skipping FirewallD checks"
    log_control \
    "4.2 Configure FirewallD" \
    "firewalld installed" \
    "Not installed" \
    "MANUAL"
    return
fi

if ! systemctl is-active firewalld &>/dev/null; then
    log_info "firewalld is installed but not active – skipping FirewallD checks"
    log_control \
    "4.2 Configure FirewallD" \
    "firewalld active" \
    "Installed but inactive" \
    "MANUAL"
    return
fi

# ------------------------------------------------------------
# 4.2.1 Ensure firewalld drops unnecessary services and ports (Manual)
# ------------------------------------------------------------

ACTIVE_ZONES=$(firewall-cmd --get-active-zones 2>/dev/null | awk '{print $1}')
OPEN_PORTS=$(firewall-cmd --list-all 2>/dev/null | grep -E "ports|services")

log_info "Manual Check Required: Review allowed services and ports in firewalld"
log_control \
"4.2.1 Ensure firewalld drops unnecessary services and ports (Manual)" \
"Only required services/ports allowed" \
"Zones=$ACTIVE_ZONES | $OPEN_PORTS" \
"MANUAL"

# ------------------------------------------------------------
# 4.2.2 Ensure firewalld loopback traffic is configured
# ------------------------------------------------------------

LO_RULE=$(firewall-cmd --direct --get-all-rules 2>/dev/null | grep -E "ipv4.*lo|ipv6.*lo")

if [[ -n "$LO_RULE" ]]; then
    log_ok "firewalld loopback traffic rules are configured"
    log_control \
    "4.2.2 Ensure firewalld loopback traffic is configured" \
    "Loopback traffic restricted" \
    "Direct rules present" \
    "COMPLIANT"
else
    log_warn "firewalld loopback traffic rules not found"
    log_control \
    "4.2.2 Ensure firewalld loopback traffic is configured" \
    "Loopback traffic restricted" \
    "No direct loopback rules found" \
    "NON-COMPLIANT"
fi
