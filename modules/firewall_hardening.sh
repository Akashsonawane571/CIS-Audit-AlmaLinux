#!/bin/bash
# ============================================================
# Phase 4 : Host-Based Firewall
# CIS Sections : 4.1 – 4.3
# ============================================================

log_section "PHASE 4 : HOST-BASED FIREWALL"

# ===================== DETAILED BANNER ======================
echo -e "${BLUE}"
echo "============================================================"
echo "      PHASE 4 : HOST-BASED FIREWALL AUDIT"
echo "------------------------------------------------------------"
echo " CIS Sections Covered : 4.1 – 4.3"
echo
echo " This phase evaluates host-based firewall configurations"
echo " to ensure proper traffic filtering and network protection."
echo " It helps enforce access control policies at the system level."
echo
echo "------------------ WHAT WILL BE CHECKED ---------------------"
echo " [1] Firewall Utility Selection"
echo "     - active firewall tool (firewalld / nftables)"
echo "     - conflicting firewall services"
echo
echo " [2] FirewallD Configuration"
echo "     - default zone configuration"
echo "     - open ports and services"
echo "     - rule enforcement"
echo
echo " [3] NFTables Configuration"
echo "     - rule sets and chains"
echo "     - default policies (accept/drop)"
echo "     - packet filtering rules"
echo
echo "------------------ SECURITY IMPACT --------------------------"
echo " Misconfiguration in this phase can lead to:"
echo " - Unauthorized network access"
echo " - Exposure of critical services"
echo " - Lack of traffic filtering and control"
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

read -rp "Press Enter to start Phase 4 audit..." _
# ============================================================

echo -e "${BLUE}This phase includes the following CIS modules:${RESET}"
echo -e "${YELLOW} 1) Firewall Utility Selection (CIS 4.1)${RESET}"
echo -e "${YELLOW} 2) FirewallD Configuration (CIS 4.2)${RESET}"
echo -e "${YELLOW} 3) NFTables Configuration (CIS 4.3)${RESET}"
echo

echo -e "${BLUE}Starting Phase 4 Audit...${RESET}"
echo

# ------------------------------------------------------------
# Execute Phase-4 CIS Modules
# ------------------------------------------------------------

start_spinner "Running Phase 4: Host-Based Firewall"

source "$BASE_DIR/modules/firewall_utility.sh"
source "$BASE_DIR/modules/firewalld.sh"
source "$BASE_DIR/modules/nftables.sh"

stop_spinner

echo
echo -e "${GREEN}Phase 4 : Host-Based Firewall Audit Completed${RESET}"
