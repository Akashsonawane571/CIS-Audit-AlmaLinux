#!/bin/bash
# ============================================================
# Phase 3 : Network
# CIS Sections : 3.1 – 3.3
# ============================================================

log_section "PHASE 3 : NETWORK HARDENING"

# ===================== DETAILED BANNER ======================
echo -e "${BLUE}"
echo "============================================================"
echo "         PHASE 3 : NETWORK HARDENING AUDIT"
echo "------------------------------------------------------------"
echo " CIS Sections Covered : 3.1 – 3.3"
echo
echo " This phase evaluates network configurations and kernel"
echo " settings to ensure secure communication and minimize"
echo " exposure to network-based attacks."
echo
echo "------------------ WHAT WILL BE CHECKED ---------------------"
echo " [1] Network Devices"
echo "     - unnecessary or insecure network interfaces"
echo "     - wireless interface status"
echo "     - device-level exposure"
echo
echo " [2] Network Kernel Modules"
echo "     - unused network protocols (e.g., DCCP, SCTP)"
echo "     - disabling insecure or unused modules"
echo
echo " [3] Network Kernel Parameters"
echo "     - sysctl configurations"
echo "     - IP forwarding restrictions"
echo "     - ICMP redirect handling"
echo "     - spoofing protection (rp_filter)"
echo
echo "------------------ SECURITY IMPACT --------------------------"
echo " Misconfiguration in this phase can lead to:"
echo " - Network-based attacks (spoofing, MITM)"
echo " - Unauthorized packet forwarding"
echo " - Exposure of unused/insecure protocols"
echo
echo "------------------ MODE -------------------------------------"
echo " Audit Only Mode (No changes will be made)"
echo
echo "------------------ SAFETY NOTICE ----------------------------"
echo " This phase only performs checks and generates findings."
echo " No system configurations will be modified."
echo "============================================================"
echo -e "${RESET}"
echo

read -rp "Press Enter to start Phase 3 audit..." _
# ============================================================

echo -e "${BLUE}This phase includes the following CIS modules:${RESET}"
echo -e "${YELLOW} 1) Network Devices (CIS 3.1)${RESET}"
echo -e "${YELLOW} 2) Network Kernel Modules (CIS 3.2)${RESET}"
echo -e "${YELLOW} 3) Network Kernel Parameters (CIS 3.3)${RESET}"
echo

echo -e "${BLUE}Starting Phase 3 Audit...${RESET}"
echo

# ------------------------------------------------------------
# Execute Phase-3 CIS Modules
# ------------------------------------------------------------

start_spinner "Running Phase 3: Network Hardening"

source "$BASE_DIR/modules/network_devices.sh"
source "$BASE_DIR/modules/network_kernel_modules.sh"
source "$BASE_DIR/modules/network_kernel_params.sh"

stop_spinner

echo
echo -e "${GREEN}Phase 3 : Network Hardening Audit Completed${RESET}"
