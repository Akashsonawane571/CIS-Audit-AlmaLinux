#!/bin/bash
# ============================================================
# CIS 5.2 – Configure Privilege Escalation
# AlmaLinux
# ============================================================

log_section "5.2 Configure Privilege Escalation"

# ------------------------------------------------------------
# 5.2.1 Ensure sudo is installed
# ------------------------------------------------------------

if rpm -q sudo &>/dev/null; then
    log_ok "sudo package is installed"
    log_control \
    "5.2.1 Ensure sudo is installed" \
    "Installed" \
    "Installed" \
    "COMPLIANT"
else
    log_warn "sudo package is not installed"
    log_control \
    "5.2.1 Ensure sudo is installed" \
    "Installed" \
    "Not installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.2.2 Ensure sudo commands use pty
# ------------------------------------------------------------

if grep -REq "^\s*Defaults\s+use_pty" /etc/sudoers /etc/sudoers.d/* 2>/dev/null; then
    log_ok "sudo is configured to use pty"
    log_control \
    "5.2.2 Ensure sudo commands use pty" \
    "use_pty enabled" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "sudo use_pty is not configured"
    log_control \
    "5.2.2 Ensure sudo commands use pty" \
    "use_pty enabled" \
    "Not configured" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.2.3 Ensure sudo log file exists
# ------------------------------------------------------------

SUDO_LOG=$(grep -REh "^\s*Defaults\s+logfile" /etc/sudoers /etc/sudoers.d/* 2>/dev/null | awk -F= '{print $2}' | tr -d '"')

if [[ -n "$SUDO_LOG" && -f "$SUDO_LOG" ]]; then
    log_ok "sudo log file exists"
    log_control \
    "5.2.3 Ensure sudo log file exists" \
    "Log file configured" \
    "$SUDO_LOG" \
    "COMPLIANT"
else
    log_warn "sudo log file is not configured or missing"
    log_control \
    "5.2.3 Ensure sudo log file exists" \
    "Log file configured" \
    "Not configured / missing" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.2.4 Ensure users must provide password for escalation
# ------------------------------------------------------------

if grep -REq "NOPASSWD" /etc/sudoers /etc/sudoers.d/* 2>/dev/null; then
    log_warn "NOPASSWD entries found in sudo configuration"
    log_control \
    "5.2.4 Ensure users must provide password for escalation" \
    "Password required" \
    "NOPASSWD found" \
    "NON-COMPLIANT"
else
    log_ok "sudo requires password for escalation"
    log_control \
    "5.2.4 Ensure users must provide password for escalation" \
    "Password required" \
    "Password required" \
    "COMPLIANT"
fi

# ------------------------------------------------------------
# 5.2.5 Ensure re-authentication is not disabled globally
# ------------------------------------------------------------

if grep -REq "!\s*authenticate" /etc/sudoers /etc/sudoers.d/* 2>/dev/null; then
    log_warn "sudo re-authentication is disabled"
    log_control \
    "5.2.5 Ensure re-authentication for privilege escalation is not disabled globally" \
    "Re-authentication enabled" \
    "Disabled" \
    "NON-COMPLIANT"
else
    log_ok "sudo re-authentication is enabled"
    log_control \
    "5.2.5 Ensure re-authentication for privilege escalation is not disabled globally" \
    "Re-authentication enabled" \
    "Enabled" \
    "COMPLIANT"
fi

# ------------------------------------------------------------
# 5.2.6 Ensure sudo authentication timeout is configured correctly
# ------------------------------------------------------------

SUDO_TIMEOUT=$(grep -REh "timestamp_timeout" /etc/sudoers /etc/sudoers.d/* 2>/dev/null | awk -F= '{print $2}')

if [[ -n "$SUDO_TIMEOUT" && "$SUDO_TIMEOUT" -le 15 ]]; then
    log_ok "sudo authentication timeout is configured correctly"
    log_control \
    "5.2.6 Ensure sudo authentication timeout is configured correctly" \
    "≤ 15 minutes" \
    "$SUDO_TIMEOUT minutes" \
    "COMPLIANT"
else
    log_warn "sudo authentication timeout is not configured correctly"
    log_control \
    "5.2.6 Ensure sudo authentication timeout is configured correctly" \
    "≤ 15 minutes" \
    "${SUDO_TIMEOUT:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.2.7 Ensure access to the su command is restricted
# ------------------------------------------------------------

if grep -q "^auth\s\+required\s\+pam_wheel.so" /etc/pam.d/su; then
    log_ok "Access to su command is restricted"
    log_control \
    "5.2.7 Ensure access to the su command is restricted" \
    "Restricted via pam_wheel" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "Access to su command is not restricted"
    log_control \
    "5.2.7 Ensure access to the su command is restricted" \
    "Restricted via pam_wheel" \
    "Not configured" \
    "NON-COMPLIANT"
fi
