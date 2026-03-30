#!/bin/bash
# ============================================================
# CIS 3.2 – Configure Network Kernel Modules
# AlmaLinux
# ============================================================

log_section "3.2 Configure Network Kernel Modules"

# ------------------------------------------------------------
# Helper: Check kernel module not loaded
# ------------------------------------------------------------

check_kernel_module_not_loaded() {
    local MODULE="$1"
    local CIS_ID="$2"
    local DESC="$3"

    if lsmod | awk '{print $1}' | grep -qw "$MODULE"; then
        log_warn "Kernel module $MODULE is loaded"
        log_control \
        "$CIS_ID $DESC" \
        "Not loaded" \
        "Loaded" \
        "NON-COMPLIANT"
    else
        log_ok "Kernel module $MODULE is not loaded"
        log_control \
        "$CIS_ID $DESC" \
        "Not loaded" \
        "Not loaded" \
        "COMPLIANT"
    fi
}

# ------------------------------------------------------------
# 3.2.x Network Kernel Module Checks
# ------------------------------------------------------------

check_kernel_module_not_loaded "dccp" "3.2.1" "Ensure dccp kernel module is not available"
check_kernel_module_not_loaded "tipc" "3.2.2" "Ensure tipc kernel module is not available"
check_kernel_module_not_loaded "rds"  "3.2.3" "Ensure rds kernel module is not available"
check_kernel_module_not_loaded "sctp" "3.2.4" "Ensure sctp kernel module is not available"
