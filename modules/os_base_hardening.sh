#!/bin/bash
# ============================================================
# Phase 1 : OS & Base Hardening
# CIS Sections : 1.2 – 1.8
# This is a PHASE CONTROLLER MODULE
# ============================================================

log_section "PHASE 1 : OS & BASE HARDENING"

# ===================== DETAILED BANNER ======================
echo -e "${BLUE}"
echo "============================================================"
echo "         PHASE 1 : OS & BASE HARDENING AUDIT"
echo "------------------------------------------------------------"
echo " CIS Sections Covered : 1.2 – 1.8"
echo
echo " This phase evaluates core operating system security"
echo " configurations to ensure a hardened and secure base system."
echo " It focuses on system integrity, boot security, and"
echo " fundamental security controls."
echo
echo "------------------ WHAT WILL BE CHECKED ---------------------"
echo " [1] Package Management"
echo "     - GPG key verification"
echo "     - repository integrity"
echo "     - secure package installation"
echo
echo " [2] SELinux Configuration"
echo "     - SELinux status (enforcing/permissive)"
echo "     - policy configuration"
echo "     - security enforcement level"
echo
echo " [3] Bootloader Security"
echo "     - GRUB password protection"
echo "     - secure boot parameters"
echo "     - unauthorized boot prevention"
echo
echo " [4] Process Hardening"
echo "     - core dump restrictions"
echo "     - address space randomization (ASLR)"
echo "     - process-level protections"
echo
echo " [5] System-wide Crypto Policy"
echo "     - approved cryptographic standards"
echo "     - weak protocol/cipher restriction"
echo
echo " [6] Warning Banners"
echo "     - login banners (/etc/issue, /etc/motd)"
echo "     - legal access warnings"
echo
echo " [7] GNOME Display Manager (GDM)"
echo "     - GUI login security settings"
echo "     - user restrictions at login screen"
echo
echo "------------------ SECURITY IMPACT --------------------------"
echo " Misconfiguration in this phase can lead to:"
echo " - System compromise at boot level"
echo " - Weak cryptographic protection"
echo " - Unauthorized local or remote access"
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

read -rp "Press Enter to start Phase 1 audit..." _
# ============================================================

echo -e "${BLUE}This phase includes the following CIS modules:${RESET}"
echo -e "${YELLOW} 1) Package Management (CIS 1.2)${RESET}"
echo -e "${YELLOW} 2) SELinux Configuration (CIS 1.3)${RESET}"
echo -e "${YELLOW} 3) Bootloader Security (CIS 1.4)${RESET}"
echo -e "${YELLOW} 4) Process Hardening (CIS 1.5)${RESET}"
echo -e "${YELLOW} 5) System-wide Crypto Policy (CIS 1.6)${RESET}"
echo -e "${YELLOW} 6) Warning Banners (CIS 1.7)${RESET}"
echo -e "${YELLOW} 7) GNOME Display Manager (CIS 1.8)${RESET}"
echo

echo -e "${BLUE}Starting Phase 1 Audit...${RESET}"
echo

# ------------------------------------------------------------
# Execute Phase-1 CIS Modules
# ------------------------------------------------------------

start_spinner "Running Phase 1: OS & Base Hardening"

source "$BASE_DIR/modules/package_management.sh"
source "$BASE_DIR/modules/selinux.sh"
source "$BASE_DIR/modules/bootloader.sh"
source "$BASE_DIR/modules/process_hardening.sh"
source "$BASE_DIR/modules/crypto_policy.sh"
source "$BASE_DIR/modules/banners.sh"
source "$BASE_DIR/modules/gdm.sh"

stop_spinner

echo
echo -e "${GREEN}Phase 1 : OS & Base Hardening Audit Completed${RESET}"
