#!/bin/bash
# ============================================================
# CIS 6.3 – Configure auditd
# AlmaLinux
# ============================================================

log_section "6.3 Configure System Auditing (auditd)"

AUDIT_CONF="/etc/audit/auditd.conf"

# ------------------------------------------------------------
# Helper – Safe parameter reader (exact key match only)
# ------------------------------------------------------------

get_audit_param() {
    local key="$1"
    awk -F '=' -v k="$key" '
        $1 ~ "^[[:space:]]*"k"[[:space:]]*$" {
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", $2)
            print $2
            exit
        }
    ' "$AUDIT_CONF" 2>/dev/null
}

# ------------------------------------------------------------
# 6.3.1.1 Ensure auditd packages are installed
# ------------------------------------------------------------

if rpm -q audit &>/dev/null; then
    log_ok "audit package is installed"
    log_control \
    "6.3.1.1 Ensure auditd packages are installed" \
    "Installed" \
    "Installed" \
    "COMPLIANT"
else
    log_warn "audit package not installed"
    log_control \
    "6.3.1.1 Ensure auditd packages are installed" \
    "Installed" \
    "Not installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.3.1.2 Ensure auditing is enabled at boot
# ------------------------------------------------------------

if grep -q "audit=1" /etc/default/grub 2>/dev/null; then
    log_ok "Audit enabled in bootloader"
    log_control \
    "6.3.1.2 Ensure auditing for processes that start prior to auditd is enabled" \
    "audit=1 set" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "Audit not enabled in bootloader"
    log_control \
    "6.3.1.2 Ensure auditing for processes that start prior to auditd is enabled" \
    "audit=1 set" \
    "Missing" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.3.1.4 Ensure auditd service is enabled and active
# ------------------------------------------------------------

if systemctl is-enabled auditd &>/dev/null && systemctl is-active auditd &>/dev/null; then
    log_ok "auditd service is enabled and active"
    log_control \
    "6.3.1.4 Ensure auditd service is enabled and active" \
    "Enabled & active" \
    "Enabled & active" \
    "COMPLIANT"
else
    log_warn "auditd service is not active"
    log_control \
    "6.3.1.4 Ensure auditd service is enabled and active" \
    "Enabled & active" \
    "Not active" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.3.2.1 Ensure audit log storage size configured
# ------------------------------------------------------------

MAX_LOG=$(get_audit_param max_log_file)

if [[ -z "$MAX_LOG" ]]; then
    log_warn "Audit log storage size not configured"
    log_control \
    "6.3.2.1 Ensure audit log storage size is configured" \
    "≥ 8 MB" \
    "Not set" \
    "NON-COMPLIANT"

elif [[ "$MAX_LOG" =~ ^[0-9]+$ && "$MAX_LOG" -ge 8 ]]; then
    log_ok "Audit log storage size configured ($MAX_LOG MB)"
    log_control \
    "6.3.2.1 Ensure audit log storage size is configured" \
    "≥ 8 MB" \
    "$MAX_LOG MB" \
    "COMPLIANT"

else
    log_warn "Audit log storage size too small ($MAX_LOG MB)"
    log_control \
    "6.3.2.1 Ensure audit log storage size is configured" \
    "≥ 8 MB" \
    "$MAX_LOG MB" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.3.2.2 Ensure audit logs not automatically deleted
# ------------------------------------------------------------

LOG_ACTION=$(get_audit_param max_log_file_action)

if [[ "$LOG_ACTION" == "keep_logs" ]]; then
    log_ok "Audit logs are retained"
    log_control \
    "6.3.2.2 Ensure audit logs are not automatically deleted" \
    "keep_logs" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "Audit logs may be deleted automatically"
    log_control \
    "6.3.2.2 Ensure audit logs are not automatically deleted" \
    "keep_logs" \
    "${LOG_ACTION:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.3.2.3 Ensure system disabled when logs full
# ------------------------------------------------------------

FULL_ACTION=$(get_audit_param disk_full_action)

if [[ "$FULL_ACTION" == "halt" || "$FULL_ACTION" == "single" ]]; then
    log_ok "System action on full audit logs configured ($FULL_ACTION)"
    log_control \
    "6.3.2.3 Ensure system is disabled when audit logs are full" \
    "halt/single" \
    "$FULL_ACTION" \
    "COMPLIANT"
else
    log_warn "System action on full audit logs not configured"
    log_control \
    "6.3.2.3 Ensure system is disabled when audit logs are full" \
    "halt/single" \
    "${FULL_ACTION:-Not set}" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.3.3.20 Ensure audit configuration is immutable
# ------------------------------------------------------------

if grep -qsE '^[[:space:]]*-e[[:space:]]+2' /etc/audit/rules.d/*.rules 2>/dev/null \
   || auditctl -s 2>/dev/null | grep -q "enabled 2"; then
    log_ok "Audit configuration is immutable"
    log_control \
    "6.3.3.20 Ensure the audit configuration is immutable" \
    "-e 2 present" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "Audit configuration is not immutable"
    log_control \
    "6.3.3.20 Ensure the audit configuration is immutable" \
    "-e 2 present" \
    "Missing" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 6.3.4 Audit tools permissions
# ------------------------------------------------------------

BAD_AUDIT_TOOLS=$(find /sbin/audit* /usr/sbin/audit* -type f -perm /022 2>/dev/null)

if [[ -z "$BAD_AUDIT_TOOLS" ]]; then
    log_ok "Audit tools permissions are secure"
    log_control \
    "6.3.4 Ensure audit tools permissions are configured" \
    "No group/world writable files" \
    "Secure" \
    "COMPLIANT"
else
    log_warn "Insecure permissions on audit tools"
    log_control \
    "6.3.4 Ensure audit tools permissions are configured" \
    "No group/world writable files" \
    "$BAD_AUDIT_TOOLS" \
    "NON-COMPLIANT"
fi

return 0
