#!/bin/bash
# ============================================================
# CIS 3.3 – Configure Network Kernel Parameters
# AlmaLinux
# ============================================================

log_section "3.3 Configure Network Kernel Parameters"

# ------------------------------------------------------------
# Helper function for sysctl compliance check
# ------------------------------------------------------------

check_sysctl_param() {
    local PARAM="$1"
    local EXPECTED="$2"
    local CIS_ID="$3"
    local DESC="$4"

    CURRENT=$(sysctl -n "$PARAM" 2>/dev/null)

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
# 3.3.x Network Kernel Parameter Checks
# ------------------------------------------------------------

check_sysctl_param "net.ipv4.ip_forward" 0 "3.3.1" "Ensure IP forwarding is disabled"
check_sysctl_param "net.ipv4.conf.all.send_redirects" 0 "3.3.2" "Ensure packet redirect sending is disabled"
check_sysctl_param "net.ipv4.conf.default.send_redirects" 0 "3.3.2" "Ensure packet redirect sending is disabled"

check_sysctl_param "net.ipv4.conf.all.accept_source_route" 0 "3.3.8" "Ensure source routed packets are not accepted"
check_sysctl_param "net.ipv4.conf.default.accept_source_route" 0 "3.3.8" "Ensure source routed packets are not accepted"

check_sysctl_param "net.ipv4.conf.all.accept_redirects" 0 "3.3.5" "Ensure ICMP redirects are not accepted"
check_sysctl_param "net.ipv4.conf.default.accept_redirects" 0 "3.3.5" "Ensure ICMP redirects are not accepted"

check_sysctl_param "net.ipv4.conf.all.secure_redirects" 0 "3.3.6" "Ensure secure ICMP redirects are not accepted"
check_sysctl_param "net.ipv4.conf.default.secure_redirects" 0 "3.3.6" "Ensure secure ICMP redirects are not accepted"

check_sysctl_param "net.ipv4.conf.all.log_martians" 1 "3.3.9" "Ensure suspicious packets are logged"
check_sysctl_param "net.ipv4.conf.default.log_martians" 1 "3.3.9" "Ensure suspicious packets are logged"

check_sysctl_param "net.ipv4.icmp_echo_ignore_broadcasts" 1 "3.3.4" "Ensure broadcast ICMP requests are ignored"
check_sysctl_param "net.ipv4.icmp_ignore_bogus_error_responses" 1 "3.3.3" "Ensure bogus ICMP responses are ignored"

check_sysctl_param "net.ipv4.conf.all.rp_filter" 1 "3.3.7" "Ensure reverse path filtering is enabled"
check_sysctl_param "net.ipv4.conf.default.rp_filter" 1 "3.3.7" "Ensure reverse path filtering is enabled"

check_sysctl_param "net.ipv4.tcp_syncookies" 1 "3.3.10" "Ensure TCP SYN cookies is enabled"

# ------------------------------------------------------------
# IPv6 specific checks (if IPv6 enabled)
# ------------------------------------------------------------

IPV6_DISABLED=$(sysctl -n net.ipv6.conf.all.disable_ipv6 2>/dev/null)

if [[ "$IPV6_DISABLED" == "0" ]]; then
    check_sysctl_param "net.ipv6.conf.all.accept_ra" 0 "3.3.11" "Ensure IPv6 router advertisements are not accepted"
    check_sysctl_param "net.ipv6.conf.default.accept_ra" 0 "3.3.11" "Ensure IPv6 router advertisements are not accepted"
else
    log_info "IPv6 is disabled – skipping IPv6 router advertisement checks"
    log_control \
    "3.3.11 Ensure IPv6 router advertisements are not accepted" \
    "IPv6 enabled" \
    "IPv6 disabled" \
    "MANUAL"
fi
