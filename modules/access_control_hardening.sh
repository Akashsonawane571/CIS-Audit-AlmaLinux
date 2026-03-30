#!/bin/bash
# ============================================================
# Phase 5 : Access Control
# CIS Sections : 5.1 – 5.4
# ============================================================

log_section "PHASE 5 : ACCESS CONTROL"

# ===================== NEW BANNER ============================
echo -e "${BLUE}"
echo "============================================================"
echo "           PHASE 5 : ACCESS CONTROL AUDIT"
echo "------------------------------------------------------------"
echo " CIS Sections Covered : 5.1 – 5.4"
echo
echo " This phase evaluates critical access control mechanisms"
echo " to ensure secure authentication, authorization, and"
echo " user account management on the system."
echo
echo "------------------ WHAT WILL BE CHECKED ---------------------"
echo " [1] SSH Server Configuration"
echo "     - Root login restrictions"
echo "     - Password authentication settings"
echo "     - Secure ciphers and protocols"
echo
echo " [2] Privilege Escalation Controls"
echo "     - sudo configuration"
echo "     - least privilege enforcement"
echo "     - unauthorized privilege detection"
echo
echo " [3] PAM (Pluggable Authentication Modules)"
echo "     - password complexity rules"
echo "     - account lockout policies"
echo "     - session security controls"
echo
echo " [4] User Accounts & Environment"
echo "     - inactive/unused accounts"
echo "     - UID/GID consistency"
echo "     - secure user environment settings"
echo
echo "------------------ SECURITY IMPACT --------------------------"
echo " Misconfiguration in this phase can lead to:"
echo " - Unauthorized system access"
echo " - Privilege escalation attacks"
echo " - Weak authentication bypass"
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

read -rp "Press Enter to start Phase 5 audit..." _

# ============================================================

echo -e "${BLUE}This phase includes the following CIS modules:${RESET}"
echo -e "${YELLOW} 1) SSH Server Configuration (CIS 5.1)${RESET}"
echo -e "${YELLOW} 2) Privilege Escalation (CIS 5.2)${RESET}"
echo -e "${YELLOW} 3) PAM Configuration (CIS 5.3)${RESET}"
echo -e "${YELLOW} 4) User Accounts & Environment (CIS 5.4)${RESET}"
echo

# ------------------------------------------------------------
# Execute Phase-5 CIS Modules (with spinner)
# ------------------------------------------------------------

start_spinner "Running Phase 5: Access Control Hardening"

source "$BASE_DIR/modules/ssh_server.sh"
source "$BASE_DIR/modules/privilege_escalation.sh"
source "$BASE_DIR/modules/pam.sh"
source "$BASE_DIR/modules/user_accounts.sh"

stop_spinner

echo
echo -e "${GREEN}Phase 5 : Access Control Hardening Audit Completed${RESET}"
