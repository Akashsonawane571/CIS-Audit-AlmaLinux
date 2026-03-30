#!/bin/bash
# ============================================================
# Logger Module (Correct Counter Model)
# ============================================================

log_info() {
    echo -e "${BLUE}[INFO]${RESET} $1"
    echo "[INFO] $1" >> "$REPORT_TXT"
}

# Display only — NO COUNTING
log_ok() {
    echo -e "${GREEN}[COMPLIANT]${RESET} $1"
}

log_warn() {
    echo -e "${RED}[NON-COMPLIANT]${RESET} $1"
}

log_section() {
    echo
    echo -e "${YELLOW}========== $1 ==========${RESET}"
    echo "========== $1 ==========" >> "$REPORT_TXT"
}

# ============================================================
# THE ONLY PLACE WHERE COUNTS HAPPEN
# ============================================================

log_control() {
    CONTROL="$1"
    CIS_VAL="$2"
    CUR_VAL="$3"
    STATUS="$4"

    # initialize safely
    : "${TOTAL_CHECKS:=0}"
    : "${COMPLIANT:=0}"
    : "${NON_COMPLIANT:=0}"
    : "${MANUAL:=0}"

    ((TOTAL_CHECKS++))

    case "$STATUS" in
        COMPLIANT)
            ((COMPLIANT++))
            ;;
        NON-COMPLIANT)
            ((NON_COMPLIANT++))
            ;;
        MANUAL)
            ((MANUAL++))
            ;;
    esac

    echo "Control: $CONTROL" >> "$REPORT_TXT"
    echo "CIS Value: $CIS_VAL" >> "$REPORT_TXT"
    echo "Current Value: $CUR_VAL" >> "$REPORT_TXT"
    echo "Status: $STATUS" >> "$REPORT_TXT"
    echo "----------------------------------" >> "$REPORT_TXT"
}
