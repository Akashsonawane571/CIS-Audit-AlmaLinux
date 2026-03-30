#!/bin/bash
# ============================================================
# CIS Audit Tool for AlmaLinux
# Author  : Akash Sonawane
# Version : 1.0
# Purpose : CIS Benchmark Audit (Audit Only – No Remediation)
# ============================================================

# ---------- Colors ----------
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
RESET="\e[0m"

# ---------- Paths ----------
BASE_DIR=$(dirname "$(realpath "$0")")
CONFIG="$BASE_DIR/config/cis_almalinux.conf"
REPORT_DIR="$BASE_DIR/reports"
REPORT_TXT="$REPORT_DIR/cis_audit_$(date +%F_%T).txt"

# ---------- Counters ----------
TOTAL_CHECKS=0
COMPLIANT=0
NON_COMPLIANT=0

mkdir -p "$REPORT_DIR"

# ============================================================
# Permission Preflight Check (ONE TIME)
# ============================================================

check_and_fix_permissions() {

    REQUIRED_DIRS=(
        "$BASE_DIR/modules"
        "$BASE_DIR/utils"
        "$BASE_DIR/report"
    )

    MISSING_PERMISSION=false

    if [ ! -x "$BASE_DIR/cis_audit.sh" ]; then
        MISSING_PERMISSION=true
    fi

    for dir in "${REQUIRED_DIRS[@]}"; do
        if [ -d "$dir" ]; then
            while IFS= read -r -d '' file; do
                if [ ! -x "$file" ]; then
                    MISSING_PERMISSION=true
                fi
            done < <(find "$dir" -type f -name "*.sh" -print0)
        fi
    done

    if [ "$MISSING_PERMISSION" = true ]; then
        echo
        echo -e "${YELLOW}[!] Some required scripts do not have execute permission.${RESET}"
        echo -e "${YELLOW}    This tool requires execute permission to perform the audit.${RESET}"
        read -rp "Do you want to apply required permissions now? (yes/no): " USER_CHOICE

        case "$USER_CHOICE" in
            yes|y|Y)
                echo -e "${BLUE}[*] Applying execute permissions...${RESET}"

                chmod +x "$BASE_DIR/cis_audit.sh"
                find "$BASE_DIR/modules" "$BASE_DIR/utils" "$BASE_DIR/report" \
                     -type f -name "*.sh" -exec chmod +x {} \;

                echo -e "${GREEN}[✓] Permissions applied successfully.${RESET}"
                ;;
            *)
                echo -e "${RED}[✗] Permission not granted. Exiting tool.${RESET}"
                exit 1
                ;;
        esac
    fi
}

# ---------- Run Permission Check ----------
check_and_fix_permissions

# ---------- Banner ----------
clear
echo -e "${BLUE}"
echo "============================================================"
echo "        CIS AUDIT TOOL – ALMALINUX"
echo "------------------------------------------------------------"
echo " Author   : Akash Sonawane"
echo " Version  : 1.0"
echo "============================================================"
echo -e "${RESET}"

# ---------- OS Validation ----------
OS_NAME=$(grep ^NAME= /etc/os-release | cut -d= -f2 | tr -d '"')

if [[ "$OS_NAME" != *"AlmaLinux"* ]]; then
    echo -e "${RED}ERROR: This tool supports AlmaLinux only.${RESET}"
    exit 1
fi

# ---------- Load Config ----------
if [ ! -f "$CONFIG" ]; then
    echo -e "${RED}ERROR: CIS config file not found.${RESET}"
    exit 1
fi
source "$CONFIG"

# ---------- Report Header ----------
{
echo "CIS Audit Report – AlmaLinux"
echo "Generated On : $(date)"
echo "Author       : Akash Sonawane"
echo "------------------------------------------------------------"
} > "$REPORT_TXT"

# ---------- Export Counters ----------
export REPORT_TXT TOTAL_CHECKS COMPLIANT NON_COMPLIANT
export RED GREEN YELLOW RESET

# ---------- Load Utils ----------
source "$BASE_DIR/utils/logger.sh"
source "$BASE_DIR/utils/report_writer.sh"
source "$BASE_DIR/utils/compliance_checker.sh"
source "$BASE_DIR/utils/helper.sh"

# ============================================================
# HARD RECORD DELIMITER (CRITICAL FOR REPORT PARSER)
# Ensures each module closes its last control block
# ============================================================
close_record_block() {
    echo "----------------------------------" >> "$REPORT_TXT"
}

# ---------- Run Modules ----------

echo -e "${YELLOW}[*] Collecting System Information...${RESET}"
source "$BASE_DIR/modules/system_info.sh"
system_info
close_record_block

echo
echo -e "${YELLOW}[*] Running CIS Audit Phases...${RESET}"
echo

# -------------------------------
# Phase 1 : OS & Base Hardening
# -------------------------------
source "$BASE_DIR/modules/os_base_hardening.sh"
close_record_block

# -------------------------------
# Phase 2 : Services Hardening
# -------------------------------
source "$BASE_DIR/modules/services_hardening.sh"
close_record_block

# -------------------------------
# Phase 3 : Network Hardening
# -------------------------------
source "$BASE_DIR/modules/network_hardening.sh"
close_record_block

# -------------------------------
# Phase 4 : Firewall Hardening
# -------------------------------
source "$BASE_DIR/modules/firewall_hardening.sh"
close_record_block

# -------------------------------
# Phase 5 : Access Control
# -------------------------------
source "$BASE_DIR/modules/access_control_hardening.sh"
close_record_block

# (Future modules)
# source "$BASE_DIR/modules/logging_auditing_hardening.sh"
# close_record_block
# source "$BASE_DIR/modules/system_maintenance_hardening.sh"
# close_record_block

# ---------- Summary ----------
echo "------------------------------------------------------------" >> "$REPORT_TXT"
echo "Audit Summary" >> "$REPORT_TXT"
echo "Total Checks     : $TOTAL_CHECKS" >> "$REPORT_TXT"
echo "Compliant        : $COMPLIANT" >> "$REPORT_TXT"
echo "Non-Compliant    : $NON_COMPLIANT" >> "$REPORT_TXT"

PERCENT=$(( COMPLIANT * 100 / TOTAL_CHECKS ))

echo "Compliance %     : $PERCENT%" >> "$REPORT_TXT"
echo "------------------------------------------------------------" >> "$REPORT_TXT"

echo
echo -e "${BLUE}============== AUDIT SUMMARY ==============${RESET}"
echo -e "Total Checks   : $TOTAL_CHECKS"
echo -e "${GREEN}Compliant      : $COMPLIANT${RESET}"
echo -e "${RED}Non-Compliant  : $NON_COMPLIANT${RESET}"
echo -e "${YELLOW}Compliance %   : $PERCENT%${RESET}"
echo -e "${BLUE}===========================================${RESET}"

# ---------- Report Format Selection ----------
echo
echo "Select Report Format:"
echo "1) PDF"
echo "2) HTML"
echo "3) CSV"
echo "4) EXCEL"
echo "5) JSON"
echo "6) XML"
read -p "Enter choice: " CHOICE

case $CHOICE in
    1) generate_pdf ;;
    2) generate_html ;;
    3) generate_csv ;;
    4) generate_excel ;;
    5) generate_json ;;
    6) generate_xml ;;
    *) echo -e "${YELLOW}Invalid choice. TXT report generated only.${RESET}" ;;
esac

echo
echo -e "${GREEN}Audit Completed Successfully.${RESET}"
echo -e "Report Location: ${REPORT_TXT}"
