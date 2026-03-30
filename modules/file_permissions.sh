#!/bin/bash
# ============================================================
# CIS 7.1 – System File Permissions
# AlmaLinux
# ============================================================

log_section "7.1 System File Permissions"

check_perm() {
    FILE=$1
    EXPECTED=$2
    DESC=$3

    if [[ -f $FILE ]]; then

        CURRENT=$(stat -c "%a" "$FILE")

        # normalize to 3 digit format
        CURRENT_FMT=$(printf "%03d" "$CURRENT")
        EXPECTED_FMT=$(printf "%03d" "$EXPECTED")

        if [[ "$CURRENT_FMT" == "$EXPECTED_FMT" ]]; then
            log_ok "$DESC permissions are correct"
            log_control "$DESC" "$EXPECTED_FMT" "$CURRENT_FMT" "COMPLIANT"
        else
            log_warn "$DESC permissions incorrect"
            log_control "$DESC" "$EXPECTED_FMT" "$CURRENT_FMT" "NON-COMPLIANT"
        fi
    else
        log_warn "$FILE not found"
        log_control "$DESC" "Exists" "Missing" "NON-COMPLIANT"
    fi
}

# ------------------------------------------------------------
# Critical file permissions
# ------------------------------------------------------------

check_perm /etc/passwd 644 "7.1.1 Ensure permissions on /etc/passwd"
check_perm /etc/passwd- 644 "7.1.2 Ensure permissions on /etc/passwd-"
check_perm /etc/group 644 "7.1.3 Ensure permissions on /etc/group"
check_perm /etc/group- 644 "7.1.4 Ensure permissions on /etc/group-"
check_perm /etc/shadow 000 "7.1.5 Ensure permissions on /etc/shadow"
check_perm /etc/shadow- 000 "7.1.6 Ensure permissions on /etc/shadow-"
check_perm /etc/gshadow 000 "7.1.7 Ensure permissions on /etc/gshadow"
check_perm /etc/gshadow- 000 "7.1.8 Ensure permissions on /etc/gshadow-"
check_perm /etc/shells 644 "7.1.9 Ensure permissions on /etc/shells"

# ------------------------------------------------------------
# 7.1.11 World writable files
# ------------------------------------------------------------

WORLD_WRITABLE=$(find / -xdev -type f -perm -0002 2>/dev/null)

if [[ -z "$WORLD_WRITABLE" ]]; then
    log_ok "No world-writable files found"
    log_control \
    "7.1.11 Ensure world writable files are secured" \
    "None" \
    "None found" \
    "COMPLIANT"
else
    log_warn "World-writable files found"
    log_control \
    "7.1.11 Ensure world writable files are secured" \
    "None" \
    "$WORLD_WRITABLE" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.1.12 Orphan files
# ------------------------------------------------------------

ORPHAN_FILES=$(find / -xdev \( -nouser -o -nogroup \) 2>/dev/null)

if [[ -z "$ORPHAN_FILES" ]]; then
    log_ok "No orphan files found"
    log_control \
    "7.1.12 Ensure no files without owner/group exist" \
    "None" \
    "None found" \
    "COMPLIANT"
else
    log_warn "Orphan files detected"
    log_control \
    "7.1.12 Ensure no files without owner/group exist" \
    "None" \
    "$ORPHAN_FILES" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.1.13 SUID/SGID review (Manual)
# ------------------------------------------------------------

SUID_FILES=$(find / -xdev -perm /6000 2>/dev/null | head)

log_info "Manual Check Required: Review SUID/SGID files"
log_control \
"7.1.13 Ensure SUID and SGID files are reviewed" \
"Manual Review" \
"Sample:\n$SUID_FILES" \
"MANUAL"
