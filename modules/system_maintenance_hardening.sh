#!/bin/bash
# ============================================================
# Phase 7 : System Maintenance
# CIS Sections : 7.1 – 7.2
# ============================================================

log_section "PHASE 7 : SYSTEM MAINTENANCE"

# ===================== DETAILED BANNER ======================
echo -e "${BLUE}"
echo "============================================================"
echo "        PHASE 7 : SYSTEM MAINTENANCE AUDIT"
echo "------------------------------------------------------------"
echo " CIS Sections Covered : 7.1 – 7.2"
echo
echo " This phase evaluates system file permissions and local"
echo " account configurations to ensure proper access control"
echo " and prevent unauthorized privilege usage."
echo
echo "------------------ WHAT WILL BE CHECKED ---------------------"
echo " [1] System File Permissions"
echo "     - critical file ownership and permissions"
echo "     - world-writable files and directories"
echo "     - SUID/SGID file checks"
echo
echo " [2] Local User & Group Settings"
echo "     - duplicate UIDs/GIDs"
echo "     - unauthorized or inactive accounts"
echo "     - proper group configurations"
echo
echo "------------------ SECURITY IMPACT --------------------------"
echo " Misconfiguration in this phase can lead to:"
echo " - Unauthorized access to sensitive files"
echo " - Privilege escalation via misconfigured permissions"
echo " - Account misuse or identity conflicts"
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

read -rp "Press Enter to start Phase 7 audit..." _
# ============================================================

echo -e "${BLUE}This phase includes the following CIS modules:${RESET}"
echo -e "${YELLOW} 1) System File Permissions (CIS 7.1)${RESET}"
echo -e "${YELLOW} 2) Local User & Group Settings (CIS 7.2)${RESET}"
echo

start_spinner "Running Phase 7: System Maintenance"

source "$BASE_DIR/modules/file_permissions.sh"
source "$BASE_DIR/modules/local_users_groups.sh"

stop_spinner

echo
echo -e "${GREEN}Phase 7 : System Maintenance Audit Completed${RESET}"
