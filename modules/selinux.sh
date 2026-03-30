#!/bin/bash
# ============================================================
# CIS 1.3 – Mandatory Access Control (SELinux)
# AlmaLinux
# ============================================================

log_section "1.3 Mandatory Access Control (SELinux)"

# ------------------------------------------------------------
# 1.3.1.1 Ensure SELinux is installed (Automated)
# ------------------------------------------------------------

SELINUX_PKG=$(rpm -q selinux-policy 2>/dev/null)

if [[ "$SELINUX_PKG" == selinux-policy* ]]; then
    log_ok "SELinux is installed"
    log_control \
    "Ensure SELinux is installed" \
    "$SELINUX_INSTALLED" \
    "Installed" \
    "COMPLIANT"
else
    log_warn "SELinux is NOT installed"
    log_control \
    "Ensure SELinux is installed" \
    "$SELINUX_INSTALLED" \
    "Not Installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.3.1.2 Ensure SELinux is not disabled in bootloader (Automated)
# ------------------------------------------------------------

GRUB_DISABLE=$(grep -E "selinux=0|enforcing=0" /etc/default/grub 2>/dev/null)

if [[ -z "$GRUB_DISABLE" ]]; then
    log_ok "SELinux is not disabled in bootloader"
    log_control \
    "Ensure SELinux is not disabled in bootloader configuration" \
    "$SELINUX_BOOT_DISABLED" \
    "Not Disabled" \
    "COMPLIANT"
else
    log_warn "SELinux is disabled in bootloader"
    log_control \
    "Ensure SELinux is not disabled in bootloader configuration" \
    "$SELINUX_BOOT_DISABLED" \
    "Disabled in GRUB" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.3.1.3 Ensure SELinux policy is configured (Automated)
# ------------------------------------------------------------

SELINUX_POLICY_CURRENT=$(grep "^SELINUXTYPE=" /etc/selinux/config | cut -d= -f2)

check_compliance \
"Ensure SELinux policy is configured" \
"$SELINUX_POLICY" \
"$SELINUX_POLICY_CURRENT" \
string \
eq

# ------------------------------------------------------------
# 1.3.1.4 Ensure SELinux mode is not disabled (Automated)
# ------------------------------------------------------------

SELINUX_MODE_CONFIG=$(grep "^SELINUX=" /etc/selinux/config | cut -d= -f2)

if [[ "$SELINUX_MODE_CONFIG" != "disabled" ]]; then
    log_ok "SELinux mode is not disabled"
    log_control \
    "Ensure SELinux mode is not disabled" \
    "not disabled" \
    "$SELINUX_MODE_CONFIG" \
    "COMPLIANT"
else
    log_warn "SELinux mode is disabled"
    log_control \
    "Ensure SELinux mode is not disabled" \
    "not disabled" \
    "$SELINUX_MODE_CONFIG" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.3.1.5 Ensure SELinux mode is enforcing (Automated)
# ------------------------------------------------------------

SELINUX_RUNTIME_MODE=$(getenforce 2>/dev/null | tr '[:upper:]' '[:lower:]')

check_compliance \
"Ensure SELinux mode is enforcing" \
"$SELINUX_MODE" \
"$SELINUX_RUNTIME_MODE" \
string \
eq

# ------------------------------------------------------------
# 1.3.1.6 Ensure no unconfined services exist (Manual)
# ------------------------------------------------------------

UNCONFINED_SERVICES_COUNT=$(ps -eZ | grep unconfined_service_t | wc -l)

log_info "Manual Check Required: Ensure no unconfined services exist"
log_control \
"Ensure no unconfined services exist (Manual)" \
"$UNCONFINED_SERVICES" \
"$UNCONFINED_SERVICES_COUNT unconfined services" \
"MANUAL"

# ------------------------------------------------------------
# 1.3.1.7 Ensure mcstrans is not installed (Automated)
# ------------------------------------------------------------

MCSTRANS_PKG=$(rpm -q mcstrans 2>/dev/null)

if [[ "$MCSTRANS_PKG" == "package mcstrans is not installed" ]]; then
    log_ok "mcstrans package is not installed"
    log_control \
    "Ensure mcstrans is not installed" \
    "$MCSTRANS_INSTALLED" \
    "Not Installed" \
    "COMPLIANT"
else
    log_warn "mcstrans package is installed"
    log_control \
    "Ensure mcstrans is not installed" \
    "$MCSTRANS_INSTALLED" \
    "Installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.3.1.8 Ensure SETroubleshoot is not installed (Automated)
# ------------------------------------------------------------

SETROUBLESHOOT_PKG=$(rpm -q setroubleshoot 2>/dev/null)

if [[ "$SETROUBLESHOOT_PKG" == "package setroubleshoot is not installed" ]]; then
    log_ok "SETroubleshoot is not installed"
    log_control \
    "Ensure SETroubleshoot is not installed" \
    "$SETROUBLESHOOT_INSTALLED" \
    "Not Installed" \
    "COMPLIANT"
else
    log_warn "SETroubleshoot is installed"
    log_control \
    "Ensure SETroubleshoot is not installed" \
    "$SETROUBLESHOOT_INSTALLED" \
    "Installed" \
    "NON-COMPLIANT"
fi
