#!/bin/bash
# ============================================================
# Compliance Checker Module
# Central engine to evaluate CIS compliance
# ============================================================

# This function handles:
# - Numeric comparison (<=, >=)
# - String comparison
# - Logging
# - Counter update
# - Report writing

check_compliance() {
    local CONTROL_NAME="$1"
    local CIS_VALUE="$2"
    local CURRENT_VALUE="$3"
    local TYPE="$4"      # numeric | string
    local OPERATOR="$5"  # le | ge | eq

    case "$TYPE" in
        numeric)
            case "$OPERATOR" in
                le) [[ "$CURRENT_VALUE" -le "$CIS_VALUE" ]] ;;
                ge) [[ "$CURRENT_VALUE" -ge "$CIS_VALUE" ]] ;;
                eq) [[ "$CURRENT_VALUE" -eq "$CIS_VALUE" ]] ;;
                *) return 2 ;;
            esac
            RESULT=$?
            ;;
        string)
            [[ "$CURRENT_VALUE" == "$CIS_VALUE" ]]
            RESULT=$?
            ;;
        *)
            RESULT=2
            ;;
    esac

    if [ "$RESULT" -eq 0 ]; then
        log_ok "$CONTROL_NAME is compliant"
        log_control "$CONTROL_NAME" "$CIS_VALUE" "$CURRENT_VALUE" "COMPLIANT"
    else
        log_warn "$CONTROL_NAME is non-compliant"
        log_control "$CONTROL_NAME" "$CIS_VALUE" "$CURRENT_VALUE" "NON-COMPLIANT"
    fi
}
