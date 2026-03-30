#!/bin/bash
# ============================================================
# CIS 1.5 – Configure Additional Process Hardening
# AlmaLinux
# ============================================================

log_section "1.5 Configure Additional Process Hardening"

# ------------------------------------------------------------
# 1.5.1 Ensure address space layout randomization (ASLR) is enabled
# ------------------------------------------------------------

ASLR_CURRENT=$(sysctl -n kernel.randomize_va_space 2>/dev/null)

check_compliance \
"Ensure address space layout randomization is enabled" \
"$ASLR_ENABLED" \
"$ASLR_CURRENT" \
numeric \
eq

# ------------------------------------------------------------
# 1.5.2 Ensure ptrace_scope is restricted
# ------------------------------------------------------------

PTRACE_CURRENT=$(sysctl -n kernel.yama.ptrace_scope 2>/dev/null)

check_compliance \
"Ensure ptrace_scope is restricted" \
"$PTRACE_SCOPE" \
"$PTRACE_CURRENT" \
numeric \
eq

# ------------------------------------------------------------
# 1.5.3 Ensure core dump backtraces are disabled
# ------------------------------------------------------------

CORE_BT_CURRENT=$(sysctl -n fs.suid_dumpable 2>/dev/null |  tr -d '[:space:]') 

check_compliance \
"Ensure core dump backtraces are disabled" \
"$CORE_DUMP_BACKTRACE" \
"$CORE_BT_CURRENT" \
numeric \
eq

# ------------------------------------------------------------
# 1.5.4 Ensure core dump storage is disabled
# ------------------------------------------------------------

CORE_PATTERN_CURRENT=$(grep -E "^Storage=" /etc/systemd/coredump.conf 2>/dev/null | cut -d= -f2)

if [[ "$CORE_PATTERN_CURRENT" == "none" || "$CORE_PATTERN_CURRENT" == "0" ]]; then
    log_ok "Core dump storage is disabled"
    log_control \
    "Ensure core dump storage is disabled" \
    "$CORE_DUMP_STORAGE" \
    "$CORE_PATTERN_CURRENT" \
    "COMPLIANT"
else
    log_warn "Core dump storage is NOT disabled"
    log_control \
    "Ensure core dump storage is disabled" \
    "$CORE_DUMP_STORAGE" \
    "${CORE_PATTERN_CURRENT:-default}" \
    "NON-COMPLIANT"
fi
