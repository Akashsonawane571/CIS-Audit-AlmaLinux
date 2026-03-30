#!/bin/bash
# ============================================================
# Phase 2 : Services
# CIS Sections : 2.1 – 2.4
# This is a PHASE CONTROLLER MODULE
# ============================================================

log_section "PHASE 2 : SERVICES HARDENING"

# ===================== DETAILED BANNER ======================
echo -e "${BLUE}"
echo "============================================================"
echo "         PHASE 2 : SERVICES HARDENING AUDIT"
echo "------------------------------------------------------------"
echo " CIS Sections Covered : 2.1 – 2.4"
echo
echo " This phase evaluates system services to ensure that"
echo " only required services are enabled and securely configured."
echo " It reduces attack surface by disabling unnecessary"
echo " or insecure services."
echo
echo "------------------ WHAT WILL BE CHECKED ---------------------"
echo " [1] Server Services"
echo "     - unnecessary network services (FTP, Telnet, etc.)"
echo "     - insecure or deprecated services"
echo "     - service exposure risk"
echo
echo " [2] Client Services"
echo "     - removal/disablement of insecure client tools"
echo "     - legacy communication tools"
echo
echo " [3] Time Synchronization"
echo "     - NTP / Chrony configuration"
echo "     - time integrity validation"
echo "     - synchronization with trusted sources"
echo
echo " [4] Job Schedulers"
echo "     - cron and at configurations"
echo "     - restricted access to scheduling"
echo "     - unauthorized job execution prevention"
echo
echo "------------------ SECURITY IMPACT --------------------------"
echo " Misconfiguration in this phase can lead to:"
echo " - Exposure of unnecessary services to attackers"
echo " - Exploitation of insecure or outdated services"
echo " - System time manipulation (affects logs & security)"
echo " - Unauthorized scheduled task execution"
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

read -rp "Press Enter to start Phase 2 audit..." _
# ============================================================

echo -e "${BLUE}This phase includes the following CIS modules:${RESET}"
echo -e "${YELLOW} 1) Server Services (CIS 2.1)${RESET}"
echo -e "${YELLOW} 2) Client Services (CIS 2.2)${RESET}"
echo -e "${YELLOW} 3) Time Synchronization (CIS 2.3)${RESET}"
echo -e "${YELLOW} 4) Job Schedulers (CIS 2.4)${RESET}"
echo

echo -e "${BLUE}Starting Phase 2 Audit...${RESET}"
echo

# ------------------------------------------------------------
# Execute Phase-2 CIS Modules
# ------------------------------------------------------------

start_spinner "Running Phase 2: Services Hardening"

source "$BASE_DIR/modules/server_services.sh"
source "$BASE_DIR/modules/client_services.sh"
source "$BASE_DIR/modules/time_sync.sh"
source "$BASE_DIR/modules/job_schedulers.sh"

stop_spinner

echo
echo -e "${GREEN}Phase 2 : Services Hardening Audit Completed${RESET}"
