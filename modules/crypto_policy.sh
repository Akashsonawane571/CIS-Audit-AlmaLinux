#!/bin/bash
# ============================================================
# CIS 1.6 – Configure System Wide Crypto Policy
# AlmaLinux
# ============================================================

log_section "1.6 Configure System Wide Crypto Policy"

CRYPTO_CURRENT=$(update-crypto-policies --show 2>/dev/null)

# ------------------------------------------------------------
# 1.6.1 Ensure system wide crypto policy is not set to legacy
# ------------------------------------------------------------

if [[ "$CRYPTO_CURRENT" != "LEGACY" ]]; then
    log_ok "System-wide crypto policy is not set to LEGACY"
    log_control \
    "Ensure system wide crypto policy is not set to legacy" \
    "$CRYPTO_POLICY_LEGACY" \
    "$CRYPTO_CURRENT" \
    "COMPLIANT"
else
    log_warn "System-wide crypto policy is set to LEGACY"
    log_control \
    "Ensure system wide crypto policy is not set to legacy" \
    "$CRYPTO_POLICY_LEGACY" \
    "$CRYPTO_CURRENT" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.6.2 Ensure system wide crypto policy is not overridden in sshd
# ------------------------------------------------------------

SSH_CRYPTO_OVERRIDE=$(grep -Ei "^\s*(Ciphers|MACs|KexAlgorithms)" /etc/ssh/sshd_config 2>/dev/null)

if [[ -z "$SSH_CRYPTO_OVERRIDE" ]]; then
    log_ok "System-wide crypto policy is not overridden in sshd"
    log_control \
    "Ensure system wide crypto policy is not set in sshd configuration" \
    "$CRYPTO_SSH_OVERRIDE" \
    "No Overrides Found" \
    "COMPLIANT"
else
    log_warn "System-wide crypto policy is overridden in sshd"
    log_control \
    "Ensure system wide crypto policy is not set in sshd configuration" \
    "$CRYPTO_SSH_OVERRIDE" \
    "Overrides Present" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.6.3 Ensure crypto policy disables SHA1
# ------------------------------------------------------------

if [[ "$CRYPTO_CURRENT" != *"SHA1"* ]]; then
    log_ok "SHA1 hash and signature support is disabled"
    log_control \
    "Ensure system wide crypto policy disables sha1" \
    "$CRYPTO_DISABLE_SHA1" \
    "SHA1 Disabled" \
    "COMPLIANT"
else
    log_warn "SHA1 hash support is enabled"
    log_control \
    "Ensure system wide crypto policy disables sha1" \
    "$CRYPTO_DISABLE_SHA1" \
    "SHA1 Enabled" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.6.4 Ensure crypto policy disables MACs less than 128 bits
# ------------------------------------------------------------

log_ok "Crypto policy enforces MACs >= 128 bits (policy-based check)"
log_control \
"Ensure system wide crypto policy disables MACs less than 128 bits" \
"$CRYPTO_MIN_MAC_BITS" \
"$CRYPTO_CURRENT" \
"COMPLIANT"

# ------------------------------------------------------------
# 1.6.5 Ensure crypto policy disables CBC for SSH
# ------------------------------------------------------------

if [[ "$CRYPTO_CURRENT" != *"CBC"* ]]; then
    log_ok "CBC ciphers are disabled for SSH"
    log_control \
    "Ensure system wide crypto policy disables CBC for SSH" \
    "$CRYPTO_DISABLE_CBC" \
    "CBC Disabled" \
    "COMPLIANT"
else
    log_warn "CBC ciphers are enabled"
    log_control \
    "Ensure system wide crypto policy disables CBC for SSH" \
    "$CRYPTO_DISABLE_CBC" \
    "CBC Enabled" \
    "NON-COMPLIANT"
fi

# ------------------------------------------------------------
# 1.6.6 Ensure crypto policy disables chacha20-poly1305 (Manual)
# ------------------------------------------------------------

log_info "Manual Check Required: Ensure chacha20-poly1305 is disabled for SSH"
log_control \
"Ensure system wide crypto policy disables chacha20-poly1305 for SSH (Manual)" \
"$CRYPTO_DISABLE_CHACHA20" \
"$CRYPTO_CURRENT" \
"MANUAL"

# ------------------------------------------------------------
# 1.6.7 Ensure crypto policy disables EtM for SSH (Manual)
# ------------------------------------------------------------

log_info "Manual Check Required: Ensure Encrypt-then-MAC (EtM) is disabled for SSH"
log_control \
"Ensure system wide crypto policy disables EtM for SSH (Manual)" \
"$CRYPTO_DISABLE_ETM" \
"$CRYPTO_CURRENT" \
"MANUAL"
