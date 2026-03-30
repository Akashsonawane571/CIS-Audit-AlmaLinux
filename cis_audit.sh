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

# ---------- Module Tracking ----------
EXECUTED_MODULES=()

mkdir -p "$REPORT_DIR"

# ============================================================
# Permission Preflight Check
# ============================================================

check_and_fix_permissions() {

    REQUIRED_DIRS=(
        "$BASE_DIR/modules"
        "$BASE_DIR/utils"
        "$BASE_DIR/reports"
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
        read -rp "Do you want to apply required permissions now? (yes/no): " USER_CHOICE

        case "$USER_CHOICE" in
            yes|y|Y)
                chmod +x "$BASE_DIR/cis_audit.sh"
                find "$BASE_DIR/modules" "$BASE_DIR/utils" "$BASE_DIR/reports" \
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

check_and_fix_permissions

# ============================================================
# BANNERS
# ============================================================

full_audit_banner() {
    clear
    echo -e "${BLUE}"
    echo "============================================================"
    echo " FULL CIS AUDIT EXECUTION"
    echo "------------------------------------------------------------"
    echo " This audit will check all CIS phases"
    echo " Mode: Audit Only (No Changes)"
    echo "============================================================"
    echo -e "${RESET}"
    read -rp "Press Enter to continue..." _
}

module_banner() {
    MODULE_NAME=$1
    clear
    echo -e "${BLUE}"
    echo "============================================================"
    echo " MODULE EXECUTION : $MODULE_NAME"
    echo "============================================================"
    echo -e "${RESET}"
}

# ============================================================
# MODULE SELECTION (MULTI RUN)
# ============================================================

select_modules() {

    MODULES=(
        "os_base_hardening.sh"
        "services_hardening.sh"
        "network_hardening.sh"
        "firewall_hardening.sh"
        "access_control_hardening.sh"
        "logging_auditing_hardening.sh"
        "system_maintenance_hardening.sh"
    )

    while true; do

        echo
        echo "=========== AVAILABLE MODULES ==========="
        for i in "${!MODULES[@]}"; do
            echo "$((i+1))) ${MODULES[$i]}"
        done
        echo "0) Finish and Generate Report"
        echo "========================================"

        read -p "Enter module number: " MOD_CHOICE

        if [ "$MOD_CHOICE" -eq 0 ]; then
            break
        fi

        INDEX=$((MOD_CHOICE-1))
        SELECTED_MODULE="${MODULES[$INDEX]}"

        if [ -z "$SELECTED_MODULE" ]; then
            echo -e "${RED}Invalid selection${RESET}"
            continue
        fi

        module_banner "$SELECTED_MODULE"

        source "$BASE_DIR/modules/$SELECTED_MODULE"

        EXECUTED_MODULES+=("$SELECTED_MODULE")

        echo
        read -rp "Do you want to run another module? (y/n): " CONTINUE

        case "$CONTINUE" in
            y|Y) continue ;;
            *) break ;;
        esac

    done
}

# ============================================================
# MENU
# ============================================================

show_menu() {
    echo
    echo "================ SELECT MODE ================="
    echo "1) Run Full Audit"
    echo "2) Select Modules"
    echo "3) Exit"
    echo "============================================="
    read -p "Enter your choice: " USER_OPTION
}

# ============================================================
# START
# ============================================================

clear
echo -e "${BLUE}"
echo "============================================================"
echo "        CIS AUDIT TOOL – ALMALINUX"
echo "============================================================"
echo -e "${RESET}"

# ---------- OS Check ----------
OS_NAME=$(grep ^NAME= /etc/os-release | cut -d= -f2 | tr -d '"')

if [[ "$OS_NAME" != *"AlmaLinux"* ]]; then
    echo -e "${RED}ERROR: AlmaLinux only supported.${RESET}"
    exit 1
fi

# ---------- Config ----------
[ -f "$CONFIG" ] || { echo "Config missing"; exit 1; }
source "$CONFIG"

# ---------- Report ----------
{
echo "CIS Audit Report"
echo "Generated On : $(date)"
echo "------------------------------------------------------------"
} > "$REPORT_TXT"

# ---------- Export ----------
export BASE_DIR REPORT_TXT TOTAL_CHECKS COMPLIANT NON_COMPLIANT
export RED GREEN YELLOW RESET

# ---------- Utils ----------
source "$BASE_DIR/utils/logger.sh"
source "$BASE_DIR/utils/report_writer.sh"
source "$BASE_DIR/utils/compliance_checker.sh"
source "$BASE_DIR/utils/helper.sh"

# ---------- System Info ----------
source "$BASE_DIR/modules/system_info.sh"
system_info

# ---------- Menu ----------
show_menu

case $USER_OPTION in
    1)
        full_audit_banner
        source "$BASE_DIR/modules/os_base_hardening.sh"
        source "$BASE_DIR/modules/services_hardening.sh"
        source "$BASE_DIR/modules/network_hardening.sh"
        source "$BASE_DIR/modules/firewall_hardening.sh"
        source "$BASE_DIR/modules/access_control_hardening.sh"
        source "$BASE_DIR/modules/logging_auditing_hardening.sh"
        source "$BASE_DIR/modules/system_maintenance_hardening.sh"
        EXECUTED_MODULES=("ALL_MODULES")
        ;;

    2)
        select_modules
        ;;

    3)
        echo "Exiting..."
        exit 0
        ;;

    *)
        echo "Invalid option"
        exit 1
        ;;
esac

# ============================================================
# SUMMARY
# ============================================================

echo "Modules Executed : ${EXECUTED_MODULES[*]}" >> "$REPORT_TXT"
echo "Total Checks     : $TOTAL_CHECKS" >> "$REPORT_TXT"
echo "Compliant        : $COMPLIANT" >> "$REPORT_TXT"
echo "Non-Compliant    : $NON_COMPLIANT" >> "$REPORT_TXT"

PERCENT=$(( COMPLIANT * 100 / TOTAL_CHECKS ))

echo "Compliance %     : $PERCENT%" >> "$REPORT_TXT"

echo
echo -e "${BLUE}============== SUMMARY ==============${RESET}"
echo "Total Checks   : $TOTAL_CHECKS"
echo "Compliant      : $COMPLIANT"
echo "Non-Compliant  : $NON_COMPLIANT"
echo "Compliance %   : $PERCENT%"
echo -e "${BLUE}=====================================${RESET}"

# ---------- Report Format ----------
echo
echo "1) PDF  2) HTML  3) CSV  4) EXCEL  5) JSON  6) XML"
read -p "Choice: " CHOICE

case $CHOICE in
    1) generate_pdf ;;
    2) generate_html ;;
    3) generate_csv ;;
    4) generate_excel ;;
    5) generate_json ;;
    6) generate_xml ;;
esac

echo
echo -e "${GREEN}Audit Completed${RESET}"
echo "Report: $REPORT_TXT"
