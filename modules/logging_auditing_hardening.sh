#!/bin/bash
# ============================================================
# Phase 6 : Logging & Auditing
# CIS Sections : 6.1 – 6.3
# ============================================================

log_section "PHASE 6 : LOGGING & AUDITING"

# ===================== DETAILED BANNER ======================
echo -e "${BLUE}"
echo "============================================================"
echo "        PHASE 6 : LOGGING & AUDITING AUDIT"
echo "------------------------------------------------------------"
echo " CIS Sections Covered : 6.1 – 6.3"
echo
echo " This phase evaluates system logging, monitoring, and"
echo " auditing configurations to ensure visibility into system"
echo " activities and detect security events."
echo
echo "------------------ WHAT WILL BE CHECKED ---------------------"
echo " [1] Integrity Checking (AIDE)"
echo "     - file integrity monitoring setup"
echo "     - database initialization"
echo "     - scheduled integrity checks"
echo
echo " [2] System Logging (journald & rsyslog)"
echo "     - logging service configuration"
echo "     - log file permissions and storage"
echo "     - centralized logging readiness"
echo
echo " [3] System Auditing (auditd)"
echo "     - auditd service status"
echo "     - audit rules configuration"
echo "     - tracking of critical system events"
echo
echo "------------------ SECURITY IMPACT --------------------------"
echo " Misconfiguration in this phase can lead to:"
echo " - Lack of visibility into system activity"
echo " - Inability to detect security incidents"
echo " - Missing forensic data for investigations"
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

read -rp "Press Enter to start Phase 6 audit..." _
# ============================================================

echo -e "${BLUE}This phase includes the following CIS modules:${RESET}"
echo -e "${YELLOW} 1) Integrity Checking (AIDE) (CIS 6.1)${RESET}"
echo -e "${YELLOW} 2) System Logging (journald & rsyslog) (CIS 6.2)${RESET}"
echo -e "${YELLOW} 3) System Auditing (auditd) (CIS 6.3)${RESET}"
echo

# ------------------------------------------------------------
# Run modules with spinner
# ------------------------------------------------------------

start_spinner "Running Phase 6: Logging & Auditing"

source "$BASE_DIR/modules/aide.sh"
source "$BASE_DIR/modules/system_logging.sh"
source "$BASE_DIR/modules/auditd.sh"

stop_spinner

echo
echo -e "${GREEN}Phase 6 : Logging & Auditing Audit Completed${RESET}"
