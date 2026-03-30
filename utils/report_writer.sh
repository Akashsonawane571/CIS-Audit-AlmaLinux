#!/bin/bash
# ============================================================
# Report Writer Module
# Converts TXT audit report to multiple formats
# ============================================================

BASE_REPORT="$REPORT_TXT"
REPORT_BASE="${BASE_REPORT%.*}"

# ------------------------------------------------------------
# Sanitize report for PDF (Unicode → ASCII)
# ------------------------------------------------------------
sanitize_for_pdf() {
    sed -e 's/≤/<=/g' \
        -e 's/≥/>=/g' \
        -e 's/≠/!=/g' \
        -e 's/→/->/g' \
        -e 's/•/-/g'
}

# ------------------------------------------------------------
# Generate MARKDOWN (Summary + System Info + Colored Tables)
# ------------------------------------------------------------
generate_markdown() {

    TOTAL=$(grep -c "^Status:" "$BASE_REPORT")
    COMPLIANT=$(grep -c "^Status: COMPLIANT" "$BASE_REPORT")
    NON_COMPLIANT=$(grep -c "^Status: NON-COMPLIANT" "$BASE_REPORT")
    MANUAL=$(grep -c "^Status: MANUAL" "$BASE_REPORT")

    if [ "$TOTAL" -gt 0 ]; then
        COMPLIANCE_PERCENT=$(( COMPLIANT * 100 / TOTAL ))
    else
        COMPLIANCE_PERCENT=0
    fi

    {
        echo "# CIS Audit Report AlmaLinux"
        echo
        echo "**Generated On:** $(date)"
        echo "**Author:** Akash Sonawane"
        echo
        echo "---"
        echo

        # ----------------------------
        # Audit Summary
        # ----------------------------
        echo "## Audit Summary"
        echo
        echo "| Total Checks | Compliant  | Non-Compliant  | Manual  | Compliance % |"
        echo "|-------------|-------------|-----------------|----------|--------------|"
        echo "| $TOTAL | $COMPLIANT | $NON_COMPLIANT | $MANUAL | **$COMPLIANCE_PERCENT%** |"
        echo
        echo "---"
        echo

        # ----------------------------
        # System Information (print as-is)
        # ----------------------------
        echo "## System Information"
        echo
        echo '```'

        awk '
        /^========== SYSTEM INFORMATION ==========/ {flag=1; next}
        flag && /^----------------------------------$/ {exit}
        flag {print}
        ' "$BASE_REPORT"

        echo '```'
        echo
        echo "---"
        echo

        # ----------------------------
        # CIS Sections (Robust Parser)
        # ----------------------------
        awk '

        # ----------- SECTION HEADERS -----------

        # Numbered CIS section (create table)
        (/^========== [0-9]+\.[0-9]+/) {
            title=$0
            gsub("=", "", title)
            print "\n## " title "\n"
            print "| Control | CIS Value | Current Value | Status |"
            print "|--------|-----------|---------------|--------|"
            next
        }

        # Phase headers (title only)
        /^========== PHASE/ {
            title=$0
            gsub("=", "", title)
            print "\n# " title "\n"
            next
        }

        # Ignore system info section completely
        /^========== SYSTEM INFORMATION/ { skip=1; next }
        skip && /^----------------------------------$/ { skip=0; next }
        skip { next }

        # ----------- RECORD PARSER -----------

        # Detect start of control block
        /^Control:/ {

            control=$0
            sub("Control: ", "", control)

            # read CIS value
            getline
            cis=$0
            sub("CIS Value: ", "", cis)

            # read current value (may be multiline)
            getline
            cur=$0
            sub("Current Value: ", "", cur)

            while (getline) {
                if ($0 ~ /^Status:/) {
                    status=$0
                    sub("Status: ", "", status)
                    break
                }
                cur = cur " " $0
            }

            # cleanup spaces
            gsub(/[[:space:]]+/, " ", cur)

            # status color classes
            cls="manual"
            if (status=="COMPLIANT") cls="pass"
            else if (status=="NON-COMPLIANT") cls="fail"

            print "|" control "|" cis "|" cur "|<span class=\"" cls "\">" status "</span>|"
        }
        ' "$BASE_REPORT"

    } > "${REPORT_BASE}.md"

    echo -e "${GREEN}[+] Markdown report generated successfully${RESET}"
}

# ------------------------------------------------------------
# PDF (Markdown → HTML → PDF using WeasyPrint)
# ------------------------------------------------------------
generate_pdf() {

    if ! command -v pandoc &>/dev/null || ! command -v weasyprint &>/dev/null; then
        echo -e "${YELLOW}[!] PDF generation skipped (pandoc/weasyprint missing)${RESET}"
        return
    fi

    TMP_MD="/tmp/cis_audit_clean.md"
    TMP_HTML="/tmp/cis_audit.html"
    TMP_CSS="/tmp/cis_audit.css"

    generate_markdown
    sanitize_for_pdf < "${REPORT_BASE}.md" > "$TMP_MD"

    pandoc "$TMP_MD" -o "$TMP_HTML"

    cat <<EOF > "$TMP_CSS"
body { font-family: Arial, sans-serif; font-size: 11pt; }
table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }
th, td { border: 1px solid #444; padding: 6px; vertical-align: top; }
th { background: #f0f0f0; }
.pass { color: green; font-weight: bold; }
.fail { color: red; font-weight: bold; }
.manual { color: orange; font-weight: bold; }
EOF

    weasyprint "$TMP_HTML" "${REPORT_BASE}.pdf" --stylesheet "$TMP_CSS"

    [ $? -eq 0 ] \
        && echo -e "${GREEN}[+] PDF report generated successfully${RESET}" \
        || echo -e "${RED}[!] PDF generation failed${RESET}"

    rm -f "$TMP_MD" "$TMP_HTML" "$TMP_CSS"
}

# ------------------------------------------------------------
# HTML / CSV / EXCEL / JSON / XML
# ------------------------------------------------------------

generate_html() {

    if ! command -v pandoc &>/dev/null; then
        echo -e "${YELLOW}[!] HTML generation skipped (pandoc missing)${RESET}"
        return
    fi

    TMP_HTML="${REPORT_BASE}.html"

    # Step 1: Generate markdown
    generate_markdown

    # Step 2: Convert markdown to FULL HTML
    pandoc "${REPORT_BASE}.md" -o "$TMP_HTML" --standalone

    # Step 3: Inject CSS (WORKING METHOD)
    sed -i '1i\
<style>\
body { font-family: Arial, sans-serif; margin: 20px; }\
table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }\
th, td { border: 1px solid #444; padding: 6px; }\
th { background-color: #f2f2f2; }\
.pass { color: green; font-weight: bold; }\
.fail { color: red; font-weight: bold; }\
.manual { color: orange; font-weight: bold; }\
</style>\
' "$TMP_HTML"

    echo -e "${GREEN}[+] HTML report generated successfully${RESET}"
}

generate_csv() {
    awk -F': ' '
    /^Control/ {control=$2}
    /^CIS Value/ {cis=$2}
    /^Current Value/ {current=$2}
    /^Status/ {
        print control "," cis "," current "," $2
    }' "$REPORT_TXT" > "${REPORT_TXT%.txt}.csv"

    echo -e "${GREEN}[+] CSV report generated successfully${RESET}"
}

generate_excel() {
    if command -v libreoffice &>/dev/null; then
        generate_csv
        libreoffice --headless --convert-to xlsx "${REPORT_TXT%.txt}.csv" --outdir "$(dirname "$REPORT_TXT")" &>/dev/null
        echo -e "${GREEN}[+] Excel report generated successfully${RESET}"
    else
        echo -e "${YELLOW}[!] Excel skipped (libreoffice missing)${RESET}"
    fi
}

generate_json() {
    echo "[" > "${REPORT_TXT%.txt}.json"

    awk -F': ' '
    /^Control/ {control=$2}
    /^CIS Value/ {cis=$2}
    /^Current Value/ {current=$2}
    /^Status/ {
        printf "{ \"Control\": \"%s\", \"CIS\": \"%s\", \"Current\": \"%s\", \"Status\": \"%s\" },\n", control, cis, current, $2
    }' "$REPORT_TXT" | sed '$ s/,$//' >> "${REPORT_TXT%.txt}.json"

    echo "]" >> "${REPORT_TXT%.txt}.json"

    echo -e "${GREEN}[+] JSON report generated successfully${RESET}"
}

generate_xml() {
    {
        echo "<CISAuditReport>"

        awk -F': ' '
        /^Control/ {control=$2}
        /^CIS Value/ {cis=$2}
        /^Current Value/ {current=$2}
        /^Status/ {
            echo "  <Control>"
            echo "    <Name>" control "</Name>"
            echo "    <CIS>" cis "</CIS>"
            echo "    <Current>" current "</Current>"
            echo "    <Status>" $2 "</Status>"
            echo "  </Control>"
        }' "$REPORT_TXT"

        echo "</CISAuditReport>"
    } > "${REPORT_TXT%.txt}.xml"

    echo -e "${GREEN}[+] XML report generated successfully${RESET}"
}
