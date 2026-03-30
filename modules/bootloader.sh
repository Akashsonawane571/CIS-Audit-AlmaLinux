#!/bin/bash
# ============================================================
# CIS 1.4 – Configure Bootloader
# AlmaLinux (GRUB2)
# ============================================================

log_section "1.4 Configure Bootloader"

GRUB_CFG="/boot/grub2/grub.cfg"
GRUB_USER_CFG="/boot/grub2/user.cfg"

# ------------------------------------------------------------
# 1.4.1 Ensure bootloader password is set (Automated)
# ------------------------------------------------------------

if [ -f "$GRUB_USER_CFG" ] && grep -q "GRUB2_PASSWORD" "$GRUB_USER_CFG"; then
    log_ok "Bootloader password is set"
    log_control \
    "Ensure bootloader password is set" \
    "$BOOTLOADER_PASSWORD_SET" \
    "Password Configured" \
    "COMPLIANT"
else
    log_warn "Bootloader password is NOT set"
    log_control \
    "Ensure bootloader password is set" \
    "$BOOTLOADER_PASSWORD_SET" \
    "Password Not Configured" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.4.2 Ensure access to bootloader config is configured (Automated)
# ------------------------------------------------------------

if [ -f "$GRUB_CFG" ]; then
    GRUB_OWNER=$(stat -c %U "$GRUB_CFG")
    GRUB_GROUP=$(stat -c %G "$GRUB_CFG")
    GRUB_PERM=$(stat -c %a "$GRUB_CFG")

    if [[ "$GRUB_OWNER" == "root" && "$GRUB_GROUP" == "root" && "$GRUB_PERM" -le 600 ]]; then
        log_ok "Bootloader configuration permissions are secure"
        log_control \
        "Ensure access to bootloader config is configured" \
        "$BOOTLOADER_CONFIG_SECURE" \
        "Owner=root Group=root Perm=$GRUB_PERM" \
        "COMPLIANT"
    else
        log_warn "Bootloader configuration permissions are NOT secure"
        log_control \
        "Ensure access to bootloader config is configured" \
        "$BOOTLOADER_CONFIG_SECURE" \
        "Owner=$GRUB_OWNER Group=$GRUB_GROUP Perm=$GRUB_PERM" \
        "NON-COMPLIANT"
    fi
else
    log_warn "Bootloader configuration file not found"
    log_control \
    "Ensure access to bootloader config is configured" \
    "$BOOTLOADER_CONFIG_SECURE" \
    "grub.cfg not found" \
    "NON-COMPLIANT"
fi
