#!/bin/bash
# ============================================================
# CIS 7.2 – Local User & Group Settings
# AlmaLinux
# ============================================================

log_section "7.2 Local User & Group Settings"

# ------------------------------------------------------------
# 7.2.1 Ensure accounts use shadowed passwords
# ------------------------------------------------------------

NO_SHADOW=$(awk -F: '($2 != "x") {print $1}' /etc/passwd)

if [[ -z "$NO_SHADOW" ]]; then
    log_ok "All accounts use shadowed passwords"
    log_control \
    "7.2.1 Ensure accounts use shadowed passwords" \
    "All users shadowed" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Some accounts are not using shadow passwords"
    log_control \
    "7.2.1 Ensure accounts use shadowed passwords" \
    "All users shadowed" \
    "$NO_SHADOW" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.2.2 Ensure /etc/shadow password fields are not empty
# ------------------------------------------------------------

EMPTY_PASS=$(awk -F: '($2 == "" ) {print $1}' /etc/shadow)

if [[ -z "$EMPTY_PASS" ]]; then
    log_ok "No empty password fields in /etc/shadow"
    log_control \
    "7.2.2 Ensure /etc/shadow password fields are not empty" \
    "No empty fields" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Users with empty password fields found"
    log_control \
    "7.2.2 Ensure /etc/shadow password fields are not empty" \
    "No empty fields" \
    "$EMPTY_PASS" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.2.3 Ensure all groups in passwd exist in group file
# ------------------------------------------------------------

MISSING_GROUPS=$(awk -F: '{print $4}' /etc/passwd | while read gid; do
    grep -q ":$gid:" /etc/group || echo "$gid"
done)

if [[ -z "$MISSING_GROUPS" ]]; then
    log_ok "All groups in passwd exist in group file"
    log_control \
    "7.2.3 Ensure all groups in passwd exist in group" \
    "All groups exist" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Missing groups detected"
    log_control \
    "7.2.3 Ensure all groups in passwd exist in group" \
    "All groups exist" \
    "$MISSING_GROUPS" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.2.4 Ensure no duplicate UIDs exist
# ------------------------------------------------------------

DUP_UID=$(cut -d: -f3 /etc/passwd | sort | uniq -d)

if [[ -z "$DUP_UID" ]]; then
    log_ok "No duplicate UIDs found"
    log_control \
    "7.2.4 Ensure no duplicate UIDs exist" \
    "Unique UIDs" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Duplicate UIDs detected"
    log_control \
    "7.2.4 Ensure no duplicate UIDs exist" \
    "Unique UIDs" \
    "$DUP_UID" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.2.5 Ensure no duplicate GIDs exist
# ------------------------------------------------------------

DUP_GID=$(cut -d: -f3 /etc/group | sort | uniq -d)

if [[ -z "$DUP_GID" ]]; then
    log_ok "No duplicate GIDs found"
    log_control \
    "7.2.5 Ensure no duplicate GIDs exist" \
    "Unique GIDs" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Duplicate GIDs detected"
    log_control \
    "7.2.5 Ensure no duplicate GIDs exist" \
    "Unique GIDs" \
    "$DUP_GID" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.2.6 Ensure no duplicate usernames exist
# ------------------------------------------------------------

DUP_USERS=$(cut -d: -f1 /etc/passwd | sort | uniq -d)

if [[ -z "$DUP_USERS" ]]; then
    log_ok "No duplicate usernames found"
    log_control \
    "7.2.6 Ensure no duplicate usernames exist" \
    "Unique usernames" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Duplicate usernames detected"
    log_control \
    "7.2.6 Ensure no duplicate usernames exist" \
    "Unique usernames" \
    "$DUP_USERS" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.2.7 Ensure no duplicate group names exist
# ------------------------------------------------------------

DUP_GROUPS=$(cut -d: -f1 /etc/group | sort | uniq -d)

if [[ -z "$DUP_GROUPS" ]]; then
    log_ok "No duplicate group names found"
    log_control \
    "7.2.7 Ensure no duplicate group names exist" \
    "Unique groups" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Duplicate group names detected"
    log_control \
    "7.2.7 Ensure no duplicate group names exist" \
    "Unique groups" \
    "$DUP_GROUPS" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.2.8 Ensure local interactive user home dirs exist
# ------------------------------------------------------------

MISSING_HOME=$(awk -F: '($3 >= 1000 && $7 !~ /nologin|false/) {print $1":"$6}' /etc/passwd | while IFS=: read user home; do
    [[ ! -d "$home" ]] && echo "$user:$home"
done)

if [[ -z "$MISSING_HOME" ]]; then
    log_ok "All users have valid home directories"
    log_control \
    "7.2.8 Ensure local user home directories exist" \
    "All homes exist" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Users missing home directories"
    log_control \
    "7.2.8 Ensure local user home directories exist" \
    "All homes exist" \
    "$MISSING_HOME" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 7.2.9 Ensure dot files permissions are secure
# ------------------------------------------------------------

BAD_DOTFILES=$(find /home -name ".*" -perm /022 2>/dev/null | head)

if [[ -z "$BAD_DOTFILES" ]]; then
    log_ok "User dot file permissions are secure"
    log_control \
    "7.2.9 Ensure user dot files access is configured" \
    "Secure permissions" \
    "Compliant" \
    "COMPLIANT"
else
    log_warn "Insecure dot file permissions found"
    log_control \
    "7.2.9 Ensure user dot files access is configured" \
    "Secure permissions" \
    "$BAD_DOTFILES" \
    "NON-COMPLIANT"
fi
