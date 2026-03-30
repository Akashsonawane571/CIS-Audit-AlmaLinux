#!/bin/bash
# ============================================================
# CIS 2.1 – Configure Server Services
# AlmaLinux
# ============================================================

log_section "2.1 Configure Server Services"

# Helper function to check service
check_service_not_in_use() {
    local SERVICE_NAME="$1"
    local CIS_ID="$2"

    if systemctl list-unit-files | grep -q "^${SERVICE_NAME}.service"; then
        SERVICE_STATE=$(systemctl is-enabled "$SERVICE_NAME" 2>/dev/null)
        SERVICE_ACTIVE=$(systemctl is-active "$SERVICE_NAME" 2>/dev/null)

        if [[ "$SERVICE_ACTIVE" == "inactive" && "$SERVICE_STATE" != "enabled" ]]; then
            log_ok "$SERVICE_NAME service is not in use"
            log_control \
            "$CIS_ID Ensure $SERVICE_NAME service is not in use" \
            "Not in use" \
            "Inactive / Disabled" \
            "COMPLIANT"
        else
            log_warn "$SERVICE_NAME service is running or enabled"
            log_control \
            "$CIS_ID Ensure $SERVICE_NAME service is not in use" \
            "Not in use" \
            "Active=$SERVICE_ACTIVE Enabled=$SERVICE_STATE" \
            "NON-COMPLIANT"
        fi
    else
        log_ok "$SERVICE_NAME service is not installed"
        log_control \
        "$CIS_ID Ensure $SERVICE_NAME service is not in use" \
        "Not installed" \
        "Not installed" \
        "COMPLIANT"
    fi
}

# ------------------------------------------------------------
# 2.1.x Server Services Checks
# ------------------------------------------------------------

check_service_not_in_use "autofs"      "2.1.1"
check_service_not_in_use "avahi-daemon" "2.1.2"
check_service_not_in_use "dhcpd"       "2.1.3"
check_service_not_in_use "named"       "2.1.4"
check_service_not_in_use "dnsmasq"     "2.1.5"
check_service_not_in_use "smb"         "2.1.6"
check_service_not_in_use "vsftpd"      "2.1.7"
check_service_not_in_use "dovecot"     "2.1.8"
check_service_not_in_use "nfs-server"  "2.1.9"
check_service_not_in_use "ypserv"      "2.1.10"
check_service_not_in_use "cups"        "2.1.11"
check_service_not_in_use "rpcbind"     "2.1.12"
check_service_not_in_use "rsyncd"      "2.1.13"
check_service_not_in_use "snmpd"       "2.1.14"
check_service_not_in_use "telnet"      "2.1.15"
check_service_not_in_use "tftp"        "2.1.16"
check_service_not_in_use "squid"       "2.1.17"
check_service_not_in_use "httpd"       "2.1.18"
check_service_not_in_use "xinetd"      "2.1.19"

# ------------------------------------------------------------
# 2.1.20 Ensure X Window Server services are not in use
# ------------------------------------------------------------

XORG_PKG=$(rpm -q xorg-x11-server-common 2>/dev/null)

if [[ "$XORG_PKG" == "package xorg-x11-server-common is not installed" ]]; then
    log_ok "X Window System is not installed"
    log_control \
    "2.1.20 Ensure X Window Server services are not in use" \
    "Not installed" \
    "Not installed" \
    "COMPLIANT"
else
    log_warn "X Window System is installed"
    log_control \
    "2.1.20 Ensure X Window Server services are not in use" \
    "Not installed" \
    "Installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 2.1.21 Ensure mail transfer agent is configured for local-only
# ------------------------------------------------------------

if systemctl is-active postfix &>/dev/null; then
    POSTFIX_INET=$(postconf -n inet_interfaces 2>/dev/null | awk '{print $3}')
    if [[ "$POSTFIX_INET" == "loopback-only" || "$POSTFIX_INET" == "localhost" ]]; then
        log_ok "Postfix is configured for local-only mode"
        log_control \
        "2.1.21 Ensure mail transfer agent is configured for local-only mode" \
        "Local-only" \
        "$POSTFIX_INET" \
        "COMPLIANT"
    else
        log_warn "Postfix is not restricted to local-only mode"
        log_control \
        "2.1.21 Ensure mail transfer agent is configured for local-only mode" \
        "Local-only" \
        "$POSTFIX_INET" \
        "NON-COMPLIANT"
    fi
else
    log_ok "Postfix service is not active"
    log_control \
    "2.1.21 Ensure mail transfer agent is configured for local-only mode" \
    "Local-only" \
    "Service not active" \
    "COMPLIANT"
fi

# ------------------------------------------------------------
# 2.1.22 Ensure only approved services are listening (Manual)
# ------------------------------------------------------------

LISTENING_SERVICES=$(ss -tulnp | grep LISTEN | wc -l)

log_info "Manual Check Required: Review listening services"
log_control \
"2.1.22 Ensure only approved services are listening (Manual)" \
"Approved services only" \
"$LISTENING_SERVICES listening sockets" \
"MANUAL"
