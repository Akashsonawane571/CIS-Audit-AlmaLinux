#!/bin/bash
# ============================================================
# System Information Module
# AlmaLinux – Audit Tool
# ============================================================

system_info() {

log_section "SYSTEM INFORMATION"

OS_NAME=$(grep ^NAME= /etc/os-release | cut -d= -f2 | tr -d '"')
OS_VERSION=$(grep VERSION= /etc/os-release | cut -d= -f2 | tr -d '"')
KERNEL_VERSION=$(uname -r)
HOSTNAME=$(hostname)
IP_ADDRESS=$(hostname -I | awk '{print $1}')
UPTIME=$(uptime -p)

CPU_MODEL=$(lscpu | awk -F: '/Model name/ {print $2}' | xargs)
CPU_CORES=$(nproc)

MEM_TOTAL=$(free -h | awk '/Mem:/ {print $2}')
DISK_ROOT=$(df -h / | awk 'NR==2 {print $5}')

SELINUX_STATUS=$(getenforce 2>/dev/null)
FIREWALL_STATUS=$(systemctl is-active firewalld 2>/dev/null)

# ---------- Screen Output ----------
echo -e "${GREEN}OS Name        : $OS_NAME${RESET}"
echo -e "${GREEN}OS Version     : $OS_VERSION${RESET}"
echo -e "${GREEN}Kernel Version : $KERNEL_VERSION${RESET}"
echo -e "${GREEN}Hostname       : $HOSTNAME${RESET}"
echo -e "${GREEN}IP Address     : $IP_ADDRESS${RESET}"
echo -e "${GREEN}Uptime         : $UPTIME${RESET}"

# ---------- Report Output ----------
{
echo "OS Name        : $OS_NAME"
echo "OS Version     : $OS_VERSION"
echo "Kernel Version : $KERNEL_VERSION"
echo "Hostname       : $HOSTNAME"
echo "IP Address     : $IP_ADDRESS"
echo "Uptime         : $UPTIME"
echo "CPU Model      : $CPU_MODEL"
echo "CPU Cores      : $CPU_CORES"
echo "Memory         : $MEM_TOTAL"
echo "Disk Usage /   : $DISK_ROOT"
echo "SELinux        : $SELINUX_STATUS"
echo "Firewall       : $FIREWALL_STATUS"
echo "----------------------------------"
} >> "$REPORT_TXT"
}
