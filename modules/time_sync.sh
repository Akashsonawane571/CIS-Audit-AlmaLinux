#!/bin/bash
# ============================================================
# CIS 2.3 – Configure Time Synchronization
# AlmaLinux
# ============================================================

log_section "2.3 Configure Time Synchronization"

# ------------------------------------------------------------
# 2.3.1 Ensure time synchronization is in use (Automated)
# ------------------------------------------------------------

if systemctl is-enabled chronyd &>/dev/null; then
    log_ok "Time synchronization service (chrony) is enabled"
    log_control \
    "2.3.1 Ensure time synchronization is in use" \
    "Enabled" \
    "chrony enabled" \
    "COMPLIANT"
else
    log_warn "Time synchronization service is not enabled"
    log_control \
    "2.3.1 Ensure time synchronization is in use" \
    "Enabled" \
    "chrony not enabled" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 2.3.2 Ensure chrony is configured (Automated)
# ------------------------------------------------------------

if [ -f /etc/chrony.conf ] && grep -Eq "^(server|pool)" /etc/chrony.conf; then
    log_ok "Chrony is configured with time sources"
    log_control \
    "2.3.2 Ensure chrony is configured" \
    "Configured" \
    "Time sources present" \
    "COMPLIANT"
else
    log_warn "Chrony is not properly configured"
    log_control \
    "2.3.2 Ensure chrony is configured" \
    "Configured" \
    "No time sources found" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 2.3.3 Ensure chrony is not run as the root user (Automated)
# ------------------------------------------------------------

CHRONY_USER=$(ps -eo user,comm | awk '$2=="chronyd"{print $1}' | sort -u)

if [[ "$CHRONY_USER" == "chrony" ]]; then
    log_ok "Chrony is running as non-root user"
    log_control \
    "2.3.3 Ensure chrony is not run as the root user" \
    "Non-root" \
    "Running as chrony" \
    "COMPLIANT"
else
    log_warn "Chrony is running as root or unknown user"
    log_control \
    "2.3.3 Ensure chrony is not run as the root user" \
    "Non-root" \
    "${CHRONY_USER:-Not running}" \
    "NON-COMPLIANT"
fi
