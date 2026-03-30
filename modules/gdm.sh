#!/bin/bash
# ============================================================
# CIS 1.8 – Configure GNOME Display Manager (GDM)
# AlmaLinux
# ============================================================

log_section "1.8 Configure GNOME Display Manager (GDM)"

GDM_CONF_DIR="/etc/dconf/db/gdm.d"
GDM_PROFILE="/etc/dconf/profile/gdm"
GDM_SERVICE="gdm"

# ------------------------------------------------------------
# 1.8.1 Ensure GNOME Display Manager is removed
# ------------------------------------------------------------

GDM_PKG=$(rpm -q gdm 2>/dev/null)

if [[ "$GDM_PKG" == "package gdm is not installed" ]]; then
    log_ok "GNOME Display Manager is not installed"
    log_control \
    "Ensure GNOME Display Manager is removed" \
    "$GDM_INSTALLED" \
    "Not Installed" \
    "COMPLIANT"
else
    log_warn "GNOME Display Manager is installed"
    log_control \
    "Ensure GNOME Display Manager is removed" \
    "$GDM_INSTALLED" \
    "Installed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.8.2 Ensure GDM login banner is configured
# ------------------------------------------------------------

if grep -R "banner-message-enable=true" "$GDM_CONF_DIR" 2>/dev/null | grep -q banner-message-enable; then
    log_ok "GDM login banner is configured"
    log_control \
    "Ensure GDM login banner is configured" \
    "$GDM_LOGIN_BANNER_CONFIGURED" \
    "Configured" \
    "COMPLIANT"
else
    log_warn "GDM login banner is not configured"
    log_control \
    "Ensure GDM login banner is configured" \
    "$GDM_LOGIN_BANNER_CONFIGURED" \
    "Not Configured" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.8.3 Ensure GDM disable-user-list option is enabled
# ------------------------------------------------------------

if grep -R "disable-user-list=true" "$GDM_CONF_DIR" 2>/dev/null | grep -q disable-user-list; then
    log_ok "GDM disable-user-list option is enabled"
    log_control \
    "Ensure GDM disable-user-list option is enabled" \
    "$GDM_DISABLE_USER_LIST" \
    "Enabled" \
    "COMPLIANT"
else
    log_warn "GDM disable-user-list option is not enabled"
    log_control \
    "Ensure GDM disable-user-list option is enabled" \
    "$GDM_DISABLE_USER_LIST" \
    "Not Enabled" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.8.4 Ensure GDM screen locks when user is idle
# ------------------------------------------------------------

if grep -R "idle-delay" "$GDM_CONF_DIR" 2>/dev/null | grep -q idle-delay; then
    log_ok "GDM screen locks when user is idle"
    log_control \
    "Ensure GDM screen locks when the user is idle" \
    "$GDM_IDLE_LOCK_ENABLED" \
    "Enabled" \
    "COMPLIANT"
else
    log_warn "GDM idle screen lock is not configured"
    log_control \
    "Ensure GDM screen locks when the user is idle" \
    "$GDM_IDLE_LOCK_ENABLED" \
    "Not Configured" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.8.5 Ensure GDM screen locks cannot be overridden
# ------------------------------------------------------------

if grep -R "lock-enabled=true" "$GDM_CONF_DIR" 2>/dev/null | grep -q lock-enabled; then
    log_ok "GDM screen lock override is disabled"
    log_control \
    "Ensure GDM screen locks cannot be overridden" \
    "$GDM_IDLE_LOCK_ENABLED" \
    "Override Disabled" \
    "COMPLIANT"
else
    log_warn "GDM screen lock override is allowed"
    log_control \
    "Ensure GDM screen locks cannot be overridden" \
    "$GDM_IDLE_LOCK_ENABLED" \
    "Override Allowed" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.8.6 Ensure GDM automatic mounting of removable media is disabled
# ------------------------------------------------------------

if grep -R "automount=false" "$GDM_CONF_DIR" 2>/dev/null | grep -q automount; then
    log_ok "GDM automatic mounting of removable media is disabled"
    log_control \
    "Ensure GDM automatic mounting of removable media is disabled" \
    "$GDM_AUTOMOUNT_DISABLED" \
    "Disabled" \
    "COMPLIANT"
else
    log_warn "GDM automatic mounting of removable media is enabled"
    log_control \
    "Ensure GDM automatic mounting of removable media is disabled" \
    "$GDM_AUTOMOUNT_DISABLED" \
    "Enabled" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.8.8 Ensure GDM autorun-never is enabled
# ------------------------------------------------------------

if grep -R "autorun-never=true" "$GDM_CONF_DIR" 2>/dev/null | grep -q autorun-never; then
    log_ok "GDM autorun-never is enabled"
    log_control \
    "Ensure GDM autorun-never is enabled" \
    "$GDM_AUTORUN_NEVER" \
    "Enabled" \
    "COMPLIANT"
else
    log_warn "GDM autorun-never is not enabled"
    log_control \
    "Ensure GDM autorun-never is enabled" \
    "$GDM_AUTORUN_NEVER" \
    "Not Enabled" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.8.10 Ensure XDMCP is not enabled
# ------------------------------------------------------------

if ! grep -R "Enable=true" /etc/gdm/custom.conf 2>/dev/null | grep -q XDMCP; then
    log_ok "XDMCP is not enabled"
    log_control \
    "Ensure XDMCP is not enabled" \
    "$XDMCP_ENABLED" \
    "Disabled" \
    "COMPLIANT"
else
    log_warn "XDMCP is enabled"
    log_control \
    "Ensure XDMCP is not enabled" \
    "$XDMCP_ENABLED" \
    "Enabled" \
    "NON-COMPLIANT"
fi
