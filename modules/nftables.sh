#!/bin/bash
# ============================================================
# CIS 4.3 – Configure NFTables
# AlmaLinux
# ============================================================

log_section "4.3 Configure NFTables"

# ------------------------------------------------------------
# Check if nftables is installed and active
# ------------------------------------------------------------

if ! rpm -q nftables &>/dev/null; then
    log_info "nftables is not installed – skipping NFTables checks"
    log_control \
    "4.3 Configure NFTables" \
    "nftables installed" \
    "Not installed" \
    "MANUAL"
    return
fi

if ! systemctl is-active nftables &>/dev/null; then
    log_info "nftables is installed but not active – skipping NFTables checks"
    log_control \
    "4.3 Configure NFTables" \
    "nftables active" \
    "Installed but inactive" \
    "MANUAL"
    return
fi

# ------------------------------------------------------------
# 4.3.1 Ensure nftables base chains exist
# ------------------------------------------------------------

BASE_CHAINS=$(nft list ruleset 2>/dev/null | grep -E "chain (input|forward|output)" | wc -l)

if [[ "$BASE_CHAINS" -ge 3 ]]; then
    log_ok "nftables base chains exist"
    log_control \
    "4.3.1 Ensure nftables base chains exist" \
    "Input, Forward, Output chains present" \
    "$BASE_CHAINS base chains found" \
    "COMPLIANT"
else
    log_warn "nftables base chains are missing"
    log_control \
    "4.3.1 Ensure nftables base chains exist" \
    "Input, Forward, Output chains present" \
    "$BASE_CHAINS base chains found" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 4.3.2 Ensure nftables established connections are configured (Manual)
# ------------------------------------------------------------

ESTABLISHED_RULE=$(nft list ruleset 2>/dev/null | grep -E "ct state established|ct state related")

log_info "Manual Check Required: Review nftables established/related connection rules"
log_control \
"4.3.2 Ensure nftables established connections are configured (Manual)" \
"Established/related allowed" \
"${ESTABLISHED_RULE:-No rule found}" \
"MANUAL"

# ------------------------------------------------------------
# 4.3.3 Ensure nftables default deny firewall policy
# ------------------------------------------------------------

DEFAULT_DROP=$(nft list ruleset 2>/dev/null | grep -E "policy drop")

if [[ -n "$DEFAULT_DROP" ]]; then
    log_ok "nftables default deny policy is configured"
    log_control \
    "4.3.3 Ensure nftables default deny firewall policy" \
    "Default deny" \
    "Drop policy present" \
    "COMPLIANT"
else
    log_warn "nftables default deny policy not found"
    log_control \
    "4.3.3 Ensure nftables default deny firewall policy" \
    "Default deny" \
    "No drop policy found" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 4.3.4 Ensure nftables loopback traffic is configured
# ------------------------------------------------------------

LO_RULE=$(nft list ruleset 2>/dev/null | grep -E "iif \"lo\"|oif \"lo\"")

if [[ -n "$LO_RULE" ]]; then
    log_ok "nftables loopback traffic rules are configured"
    log_control \
    "4.3.4 Ensure nftables loopback traffic is configured" \
    "Loopback traffic restricted" \
    "Loopback rules present" \
    "COMPLIANT"
else
    log_warn "nftables loopback traffic rules not found"
    log_control \
    "4.3.4 Ensure nftables loopback traffic is configured" \
    "Loopback traffic restricted" \
    "No loopback rules found" \
    "NON-COMPLIANT"
fi
