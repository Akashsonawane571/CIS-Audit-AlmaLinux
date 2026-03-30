#!/bin/bash
# ============================================================
# CIS 6.2 – Configure System Logging (journald + rsyslog)
# AlmaLinux
# ============================================================

log_section "6.2 Configure System Logging"

# ------------------------------------------------------------
# 6.2.1.1 Ensure journald service is enabled and active
# ------------------------------------------------------------

if systemctl is-enabled systemd-journald &>/dev/null && systemctl is-active systemd-journald &>/dev/null; then
    log_ok "systemd-journald service is enabled and active"
    log_control \
    "6.2.1.1 Ensure journald service is enabled and active" \
    "Enabled & active" \
    "Enabled & active" \
    "COMPLIANT"
else
    log_warn "systemd-journald service is not active"
    log_control \
    "6.2.1.1 Ensure journald service is enabled and active" \
    "Enabled & active" \
    "Not active" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.2.2.2 Ensure journald ForwardToSyslog is disabled
# ------------------------------------------------------------

JOURNAL_CONF="/etc/systemd/journald.conf"
FORWARD_SYSLOG=$(grep -Ei "^ForwardToSyslog" $JOURNAL_CONF 2>/dev/null | awk -F= '{print $2}')

if [[ "$FORWARD_SYSLOG" == "no" ]]; then
    log_ok "journald ForwardToSyslog is disabled"
    log_control \
    "6.2.2.2 Ensure journald ForwardToSyslog is disabled" \
    "no" \
    "no" \
    "COMPLIANT"
else
    log_warn "journald ForwardToSyslog is not disabled"
    log_control \
    "6.2.2.2 Ensure journald ForwardToSyslog is disabled" \
    "no" \
    "${FORWARD_SYSLOG:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.2.2.3 Ensure journald Compress is configured
# ------------------------------------------------------------

COMPRESS=$(grep -Ei "^Compress" $JOURNAL_CONF 2>/dev/null | awk -F= '{print $2}')

if [[ "$COMPRESS" == "yes" ]]; then
    log_ok "journald compression is enabled"
    log_control \
    "6.2.2.3 Ensure journald Compress is configured" \
    "yes" \
    "yes" \
    "COMPLIANT"
else
    log_warn "journald compression is not enabled"
    log_control \
    "6.2.2.3 Ensure journald Compress is configured" \
    "yes" \
    "${COMPRESS:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.2.2.4 Ensure journald Storage is configured
# ------------------------------------------------------------

STORAGE=$(grep -Ei "^Storage" $JOURNAL_CONF 2>/dev/null | awk -F= '{print $2}')

if [[ "$STORAGE" == "persistent" ]]; then
    log_ok "journald storage is persistent"
    log_control \
    "6.2.2.4 Ensure journald Storage is configured" \
    "persistent" \
    "persistent" \
    "COMPLIANT"
else
    log_warn "journald storage is not persistent"
    log_control \
    "6.2.2.4 Ensure journald Storage is configured" \
    "persistent" \
    "${STORAGE:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.2.3.1 Ensure rsyslog is installed
# ------------------------------------------------------------

if rpm -q rsyslog &>/dev/null; then
    log_ok "rsyslog is installed"
    log_control \
    "6.2.3.1 Ensure rsyslog is installed" \
    "Installed" \
    "Installed" \
    "COMPLIANT"
else
    log_warn "rsyslog is not installed"
    log_control \
    "6.2.3.1 Ensure rsyslog is installed" \
    "Installed" \
    "Not installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.2.3.2 Ensure rsyslog service is enabled and active
# ------------------------------------------------------------

if systemctl is-enabled rsyslog &>/dev/null && systemctl is-active rsyslog &>/dev/null; then
    log_ok "rsyslog service is enabled and active"
    log_control \
    "6.2.3.2 Ensure rsyslog service is enabled and active" \
    "Enabled & active" \
    "Enabled & active" \
    "COMPLIANT"
else
    log_warn "rsyslog service is not active"
    log_control \
    "6.2.3.2 Ensure rsyslog service is enabled and active" \
    "Enabled & active" \
    "Not active" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.2.3.3 Ensure journald sends logs to rsyslog
# ------------------------------------------------------------

if grep -q "ForwardToSyslog=yes" $JOURNAL_CONF 2>/dev/null; then
    log_ok "journald forwards logs to rsyslog"
    log_control \
    "6.2.3.3 Ensure journald is configured to send logs to rsyslog" \
    "ForwardToSyslog=yes" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "journald not forwarding logs to rsyslog"
    log_control \
    "6.2.3.3 Ensure journald is configured to send logs to rsyslog" \
    "ForwardToSyslog=yes" \
    "Not configured" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.2.4.1 Ensure access to all logfiles has been configured
# ------------------------------------------------------------

BAD_LOG_PERMS=$(find /var/log -type f -perm /037 2>/dev/null)

if [[ -z "$BAD_LOG_PERMS" ]]; then
    log_ok "Log file permissions are secure"
    log_control \
    "6.2.4.1 Ensure access to all logfiles has been configured" \
    "No world/group writable logs" \
    "Secure" \
    "COMPLIANT"
else
    log_warn "Insecure log file permissions found"
    log_control \
    "6.2.4.1 Ensure access to all logfiles has been configured" \
    "No world/group writable logs" \
    "$BAD_LOG_PERMS" \
    "NON-COMPLIANT"
fi
