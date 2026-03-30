#!/bin/bash
# ============================================================
# CIS 5.3 – Pluggable Authentication Modules (PAM)
# AlmaLinux / RHEL 8/9 Compatible
# ============================================================

log_section "5.3 Configure Pluggable Authentication Modules (PAM)"

# ------------------------------------------------------------
# Helper: Detect authselect profile path
# ------------------------------------------------------------
get_authselect_profile() {
    PROFILE_ID="$(authselect current -r 2>/dev/null | awk '{print $1}')"
    if [[ -n "$PROFILE_ID" && -d "/etc/authselect/$PROFILE_ID" ]]; then
        echo "/etc/authselect/$PROFILE_ID"
    fi
}

AUTHSELECT_DIR="$(get_authselect_profile)"

# ------------------------------------------------------------
# 5.3.1 Package checks
# ------------------------------------------------------------
for pkg in pam authselect libpwquality; do
    if rpm -q "$pkg" &>/dev/null; then
        log_ok "$pkg package is installed"
        log_control "5.3.1 Ensure $pkg is installed" "Installed" "Installed" "COMPLIANT"
    else
        log_warn "$pkg package is not installed"
        log_control "5.3.1 Ensure $pkg is installed" "Installed" "Not installed" "NON-COMPLIANT"
    fi
done

# ------------------------------------------------------------
# Active profile
# ------------------------------------------------------------
if [[ -n "$AUTHSELECT_DIR" ]]; then
    log_ok "authselect profile is active: $(basename "$AUTHSELECT_DIR")"
    log_control "5.3.2.1 Ensure active authselect profile includes pam modules" \
    "PAM modules included" "$(basename "$AUTHSELECT_DIR")" "COMPLIANT"
else
    log_warn "No active authselect profile detected"
    log_control "5.3.2.1 Ensure active authselect profile includes pam modules" \
    "PAM modules included" "Not configured" "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# Correct PAM module detection (RHEL8/9 aware)
# ------------------------------------------------------------
check_pam_module() {

    local MODULE="$1"
    local CIS_ID="$2"
    local DESC="$3"
    local FOUND="no"

    # Preferred: authselect profile
    if [[ -n "$AUTHSELECT_DIR" ]]; then
        if grep -R "$MODULE" "$AUTHSELECT_DIR" &>/dev/null; then
            FOUND="yes"
        fi
    fi

    # fallback legacy
    if [[ "$FOUND" == "no" ]]; then
        if grep -R "$MODULE" /etc/pam.d/system-auth /etc/pam.d/password-auth &>/dev/null; then
            FOUND="yes"
        fi
    fi

    if [[ "$FOUND" == "yes" ]]; then
        log_ok "$MODULE module is enabled"
        log_control "$CIS_ID $DESC" "Enabled" "Present" "COMPLIANT"
    else
        log_warn "$MODULE module is not enabled"
        log_control "$CIS_ID $DESC" "Enabled" "Not present" "NON-COMPLIANT"
    fi
}

# ------------------------------------------------------------
# 5.3.2.x module checks
# ------------------------------------------------------------
check_pam_module "pam_faillock.so"   "5.3.2.2" "Ensure pam_faillock module is enabled"
check_pam_module "pam_pwquality.so"  "5.3.2.3" "Ensure pam_pwquality module is enabled"
check_pam_module "pam_pwhistory.so"  "5.3.2.4" "Ensure pam_pwhistory module is enabled"
check_pam_module "pam_unix.so"       "5.3.2.5" "Ensure pam_unix module is enabled"

# ------------------------------------------------------------
# 5.3.3.3.1 Password history remember
# ------------------------------------------------------------
PWHISTORY_REMEMBER=""

# preferred: pwhistory.conf
if [[ -f /etc/security/pwhistory.conf ]]; then
    PWHISTORY_REMEMBER=$(awk -F= '/^\s*remember\s*=/{print $2}' /etc/security/pwhistory.conf | tr -d ' ')
fi

# fallback: authselect profile
if [[ -z "$PWHISTORY_REMEMBER" && -n "$AUTHSELECT_DIR" ]]; then
    PWHISTORY_REMEMBER=$(grep "pam_pwhistory.so" "$AUTHSELECT_DIR/system-auth" 2>/dev/null \
                        | grep -o "remember=[0-9]*" | cut -d= -f2)
fi

# fallback: effective
if [[ -z "$PWHISTORY_REMEMBER" ]]; then
    PWHISTORY_REMEMBER=$(grep "pam_pwhistory.so" /etc/pam.d/system-auth 2>/dev/null \
                        | grep -o "remember=[0-9]*" | cut -d= -f2)
fi

if [[ -n "$PWHISTORY_REMEMBER" && "$PWHISTORY_REMEMBER" -ge 5 ]]; then
    log_ok "Password history remember is configured"
    log_control "5.3.3.3.1 Ensure password history remember is configured" \
    "remember ≥ 5" "$PWHISTORY_REMEMBER" "COMPLIANT"
else
    log_warn "Password history remember is not configured correctly"
    log_control "5.3.3.3.1 Ensure password history remember is configured" \
    "remember ≥ 5" "${PWHISTORY_REMEMBER:-Not set}" "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.3.3.2.2 Password length
# ------------------------------------------------------------
MINLEN=$(grep -E "^\s*minlen" /etc/security/pwquality.conf | awk -F= '{print $2}' | xargs)

if [[ -n "$MINLEN" && "$MINLEN" -ge 14 ]]; then
    log_ok "Password minimum length is configured"
    log_control "5.3.3.2.2 Ensure password length is configured" \
    "minlen ≥ 14" "$MINLEN" "COMPLIANT"
else
    log_warn "Password minimum length is not configured correctly"
    log_control "5.3.3.2.2 Ensure password length is configured" \
    "minlen ≥ 14" "${MINLEN:-Not set}" "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 5.3.3.1.1 Failed attempts lockout
# ------------------------------------------------------------
FAILLOCK_DENY=""

if [[ -f /etc/security/faillock.conf ]]; then
    FAILLOCK_DENY=$(awk -F= '/^\s*deny\s*=/{print $2}' /etc/security/faillock.conf | tr -d ' ')
fi

if [[ -z "$FAILLOCK_DENY" && -n "$AUTHSELECT_DIR" ]]; then
    FAILLOCK_DENY=$(grep "pam_faillock.so" "$AUTHSELECT_DIR/system-auth" 2>/dev/null \
                   | grep -o "deny=[0-9]*" | cut -d= -f2)
fi

if [[ -n "$FAILLOCK_DENY" && "$FAILLOCK_DENY" -le 5 ]]; then
    log_ok "Password lockout attempts are configured"
    log_control "5.3.3.1.1 Ensure password failed attempts lockout is configured" \
    "deny ≤ 5" "$FAILLOCK_DENY" "COMPLIANT"
else
    log_warn "Password lockout attempts are not configured correctly"
    log_control "5.3.3.1.1 Ensure password failed attempts lockout is configured" \
    "deny ≤ 5" "${FAILLOCK_DENY:-Not set}" "NON-COMPLIANT"
fi
