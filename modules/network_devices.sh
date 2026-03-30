#!/bin/bash
# ============================================================
# CIS 3.1 – Configure Network Devices
# AlmaLinux
# ============================================================

log_section "3.1 Configure Network Devices"

# ------------------------------------------------------------
# 3.1.1 Ensure IPv6 status is identified (Manual)
# ------------------------------------------------------------

IPV6_STATUS=$(sysctl -n net.ipv6.conf.all.disable_ipv6 2>/dev/null)

if [[ "$IPV6_STATUS" == "1" ]]; then
    IPV6_STATE="Disabled"
else
    IPV6_STATE="Enabled"
fi

log_info "Manual Check Required: Review IPv6 usage"
log_control \
"3.1.1 Ensure IPv6 status is identified (Manual)" \
"IPv6 status identified" \
"$IPV6_STATE" \
"MANUAL"

# ------------------------------------------------------------
# 3.1.2 Ensure wireless interfaces are disabled
# ------------------------------------------------------------

WIRELESS_IFACES=$(iw dev 2>/dev/null | awk '$1=="Interface"{print $2}')

if [[ -z "$WIRELESS_IFACES" ]]; then
    log_ok "No wireless interfaces detected"
    log_control \
    "3.1.2 Ensure wireless interfaces are disabled" \
    "No wireless interfaces" \
    "None detected" \
    "COMPLIANT"
else
    log_warn "Wireless interfaces detected"
    log_control \
    "3.1.2 Ensure wireless interfaces are disabled" \
    "No wireless interfaces" \
    "$WIRELESS_IFACES" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 3.1.3 Ensure bluetooth services are not in use
# ------------------------------------------------------------

if systemctl list-unit-files | grep -q "^bluetooth.service"; then
    BT_ACTIVE=$(systemctl is-active bluetooth 2>/dev/null)
    BT_ENABLED=$(systemctl is-enabled bluetooth 2>/dev/null)

    if [[ "$BT_ACTIVE" == "inactive" && "$BT_ENABLED" != "enabled" ]]; then
        log_ok "Bluetooth service is not in use"
        log_control \
        "3.1.3 Ensure bluetooth services are not in use" \
        "Not in use" \
        "Inactive / Disabled" \
        "COMPLIANT"
    else
        log_warn "Bluetooth service is active or enabled"
        log_control \
        "3.1.3 Ensure bluetooth services are not in use" \
        "Not in use" \
        "Active=$BT_ACTIVE Enabled=$BT_ENABLED" \
        "NON-COMPLIANT"
    fi
else
    log_ok "Bluetooth service is not installed"
    log_control \
    "3.1.3 Ensure bluetooth services are not in use" \
    "Not installed" \
    "Not installed" \
    "COMPLIANT"
fi
