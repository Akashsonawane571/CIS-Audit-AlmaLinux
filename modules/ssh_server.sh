#!/bin/bash
# ============================================================
# CIS 5.1 – Configure SSH Server
# AlmaLinux
# ============================================================

log_section "5.1 Configure SSH Server"

SSHD_CONFIG="/etc/ssh/sshd_config"

# ------------------------------------------------------------
# Check sshd_config existence
# ------------------------------------------------------------

if [[ ! -f "$SSHD_CONFIG" ]]; then
    log_warn "sshd_config not found – SSH server may not be installed"
    log_control \
    "5.1 Configure SSH Server" \
    "sshd_config present" \
    "Not found" \
    "NON-COMPLIANT"
    return
fi

# ------------------------------------------------------------
# Helper: check sshd_config parameter
# ------------------------------------------------------------

check_sshd_param() {
    local PARAM="$1"
    local EXPECTED="$2"
    local CIS_ID="$3"
    local DESC="$4"

    CURRENT=$(sshd -T -C user=root -C host=localhost -C addr=127.0.0.1 2>/dev/null \
    | grep -i "^${PARAM,,} " | awk '{print $2}')

    if [[ "$CURRENT" == "$EXPECTED" ]]; then
        log_ok "$PARAM is set correctly"
        log_control \
        "$CIS_ID $DESC" \
        "$EXPECTED" \
        "$CURRENT" \
        "COMPLIANT"
    else
        log_warn "$PARAM is not set correctly"
        log_control \
        "$CIS_ID $DESC" \
        "$EXPECTED" \
        "${CURRENT:-Not set}" \
        "NON-COMPLIANT"
    fi
}

# ------------------------------------------------------------
# Special Check: SSH Protocol Version
# OpenSSH >=7 always uses protocol 2 (protocol 1 removed)
# ------------------------------------------------------------

check_protocol() {

    if ssh -Q protocol-version 2>/dev/null | grep -q "^2$"; then
        log_ok "Only SSH protocol 2 is supported"
        log_control \
        "5.1 Ensure SSH Protocol is set to 2" \
        "Protocol 2 only" \
        "Protocol 2 only" \
        "COMPLIANT"
    else
        log_warn "Protocol 1 may be supported"
        log_control \
        "5.1 Ensure SSH Protocol is set to 2" \
        "Protocol 2 only" \
        "Protocol 1 detected" \
        "NON-COMPLIANT"
    fi
}

# ------------------------------------------------------------
# 5.1.x SSH Configuration Checks
# ------------------------------------------------------------

check_protocol

check_sshd_param "PermitRootLogin" "no" "5.1.20" "Ensure SSH root login is disabled"

check_sshd_param "PermitEmptyPasswords" "no" "5.1.19" "Ensure empty passwords are disabled"

check_sshd_param "MaxAuthTries" "4" "5.1.16" "Ensure MaxAuthTries is configured"

check_sshd_param "LoginGraceTime" "60" "5.1.14" "Ensure LoginGraceTime is configured"

check_sshd_param "ClientAliveInterval" "300" "5.1.9" "Ensure ClientAliveInterval is configured"

check_sshd_param "ClientAliveCountMax" "0" "5.1.9" "Ensure ClientAliveCountMax is configured"

check_sshd_param "IgnoreRhosts" "yes" "5.1.13" "Ensure IgnoreRhosts is enabled"

check_sshd_param "HostbasedAuthentication" "no" "5.1.12" "Ensure HostbasedAuthentication is disabled"

check_sshd_param "PermitUserEnvironment" "no" "5.1.21" "Ensure PermitUserEnvironment is disabled"

check_sshd_param "UsePAM" "yes" "5.1.22" "Ensure UsePAM is enabled"

# --- Special Handling: X11 Forwarding ---
X11=$(sshd -T -C user=root -C host=localhost -C addr=127.0.0.1 2>/dev/null | awk '/^x11forwarding /{print $2}')
DISABLE=$(sshd -T -C user=root -C host=localhost -C addr=127.0.0.1 2>/dev/null | awk '/^disableforwarding /{print $2}')

if [[ "$X11" == "no" || "$DISABLE" == "yes" ]]; then
    log_ok "X11 forwarding effectively disabled"
    log_control \
    "5.1.10 Ensure X11 forwarding is disabled" \
    "disabled" \
    "x11forwarding=$X11 disableforwarding=$DISABLE" \
    "COMPLIANT"
else
    log_warn "X11 forwarding enabled"
    log_control \
    "5.1.10 Ensure X11 forwarding is disabled" \
    "disabled" \
    "x11forwarding=$X11 disableforwarding=$DISABLE" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.1.8 Ensure SSH warning banner is configured
# ------------------------------------------------------------

BANNER_FILE=$(grep -Ei "^Banner" "$SSHD_CONFIG" | awk '{print $2}')

if [[ -n "$BANNER_FILE" && -f "$BANNER_FILE" ]]; then
    log_ok "SSH warning banner is configured"
    log_control \
    "5.1.8 Ensure SSH warning banner is configured" \
    "Banner file configured" \
    "$BANNER_FILE" \
    "COMPLIANT"
else
    log_warn "SSH warning banner is not configured"
    log_control \
    "5.1.8 Ensure SSH warning banner is configured" \
    "Banner file configured" \
    "Not configured" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.1.1 Ensure permissions on sshd_config are configured
# ------------------------------------------------------------

PERM=$(stat -c %a "$SSHD_CONFIG")
OWNER=$(stat -c %U "$SSHD_CONFIG")
GROUP=$(stat -c %G "$SSHD_CONFIG")

if [[ "$OWNER" == "root" && "$GROUP" == "root" && "$PERM" -le 600 ]]; then
    log_ok "sshd_config permissions are secure"
    log_control \
    "5.1.1 Ensure permissions on sshd_config are configured" \
    "root:root 600 or less" \
    "$OWNER:$GROUP $PERM" \
    "COMPLIANT"
else
    log_warn "sshd_config permissions are not secure"
    log_control \
    "5.1.1 Ensure permissions on sshd_config are configured" \
    "root:root 600 or less" \
    "$OWNER:$GROUP $PERM" \
    "NON-COMPLIANT"
fi

