#!/bin/bash
# ============================================================
# CIS 1.2 – Package Management
# AlmaLinux
# ============================================================

log_section "1.2 Package Management"

# ------------------------------------------------------------
# 1.2.1.1 Ensure GPG keys are configured (Manual)
# ------------------------------------------------------------

RPM_GPG_KEYS=$(ls /etc/pki/rpm-gpg/ 2>/dev/null | wc -l)

log_info "Manual Check Required: Ensure GPG keys are configured"
log_control \
"Ensure GPG keys are configured (Manual)" \
"Configured" \
"Found $RPM_GPG_KEYS GPG key files" \
"MANUAL"

# ------------------------------------------------------------
# 1.2.1.2 Ensure gpgcheck is globally activated (Automated)
# ------------------------------------------------------------

GPGCHECK_CURRENT=$(grep -R "^[[:space:]]*gpgcheck" /etc/yum.repos.d/*.repo 2>/dev/null \
                   | awk -F= '{print $2}' | sort -u)

if [[ "$GPGCHECK_CURRENT" == "1" ]]; then
    log_ok "Global gpgcheck is enabled"
    log_control \
    "Ensure gpgcheck is globally activated" \
    "$GPGCHECK_GLOBAL" \
    "$GPGCHECK_CURRENT" \
    "COMPLIANT"
else
    log_warn "Global gpgcheck is NOT enabled"
    log_control \
    "Ensure gpgcheck is globally activated" \
    "$GPGCHECK_GLOBAL" \
    "$GPGCHECK_CURRENT" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.2.1.3 Ensure repo_gpgcheck is globally activated (Manual)
# ------------------------------------------------------------

REPO_GPGCHECK_CURRENT=$(grep -R "^[[:space:]]*repo_gpgcheck" /etc/yum.repos.d/*.repo 2>/dev/null \
 | awk -F= '{print $2}' | sort -u | tr '\n' ',' | sed 's/,$//')


log_info "Manual Check Required: Ensure repo_gpgcheck is enabled"
log_control \
"Ensure repo_gpgcheck is globally activated (Manual)" \
"$REPO_GPGCHECK_GLOBAL" \
"$REPO_GPGCHECK_CURRENT" \
"MANUAL"

# ------------------------------------------------------------
# 1.2.1.4 Ensure package manager repositories are configured (Manual)
# ------------------------------------------------------------

REPO_FILES_COUNT=$(ls /etc/yum.repos.d/*.repo 2>/dev/null | wc -l)

log_info "Manual Check Required: Ensure package repositories are properly configured"
log_control \
"Ensure package manager repositories are configured (Manual)" \
"Configured" \
"Found $REPO_FILES_COUNT repo files" \
"MANUAL"

# ------------------------------------------------------------
# 1.2.2.1 Ensure updates, patches, and security software are installed (Manual)
# ------------------------------------------------------------

UPDATES_OUTPUT=$(dnf check-update 2>&1)
DNF_EXIT_CODE=$?

if [[ $DNF_EXIT_CODE -eq 0 ]]; then
    UPDATES_STATUS="No updates available"
elif [[ $DNF_EXIT_CODE -eq 100 ]]; then
    UPDATES_STATUS="Updates available"
else
    UPDATES_STATUS="Unable to verify (network/repo issue)"
fi

log_info "Manual Check Required: Ensure updates and patches are installed"
log_control \
"Ensure updates, patches, and security software are installed (Manual)" \
"$AUTO_SECURITY_UPDATES" \
"$UPDATES_STATUS" \
"MANUAL"
