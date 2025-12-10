#!/bin/bash
# =======================================
# macOS Security & System Audit (v2)
# Author: Abdur Humaz
# =======================================

TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BASE_DIR="$(cd "$(dirname "$0")"/.. && pwd)"
LOG_DIR="$BASE_DIR/logs"
LOG_FILE="$LOG_DIR/system_audit_$TIMESTAMP.log"
mkdir -p "$LOG_DIR"

# --- helpers ---
# ANSI colors
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
RESET="\033[0m"

note() {
  echo -e "$@" | tee -a "$LOG_FILE"
}

status_ok() {
  echo -e "${GREEN}✔ $1${RESET}" | tee -a "$LOG_FILE"
}

status_warn() {
  echo -e "${YELLOW}⚠ $1${RESET}" | tee -a "$LOG_FILE"
}

status_bad() {
  echo -e "${RED}✖ $1${RESET}" | tee -a "$LOG_FILE"
}

section() { echo "" | tee -a "$LOG_FILE"; echo "[+] $@" | tee -a "$LOG_FILE"; }
notify() { /usr/bin/osascript -e "display notification \"$2\" with title \"$1\"" >/dev/null 2>&1; }

echo "===== macOS Security & System Audit =====" | tee "$LOG_FILE"
echo "Generated: $TIMESTAMP" | tee -a "$LOG_FILE"
section "Environment"
note "User: $(id -un)"
note "Host: $(scutil --get ComputerName 2>/dev/null || hostname)"
note "macOS: $(sw_vers -productVersion) ($(sw_vers -buildVersion))"

# 1) FileVault
section "FileVault status"
FV_STATUS_RAW="$(fdesetup status 2>&1)"
note "$FV_STATUS_RAW"
FV_OK=1
echo "$FV_STATUS_RAW" | grep -qi "is on" || FV_OK=0

# 2) Firewall (robust check on modern macOS)
section "Firewall status (0=Off,1=On,2=On/Essential)"
# primary method
FW_NUM="$(/usr/bin/defaults read /Library/Preferences/com.apple.alf globalstate 2>/dev/null || echo "")"
# fallback method (enabled/disabled)
if [ -z "$FW_NUM" ]; then
  FW_TXT="$(/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null || true)"
  # Convert to numeric: enabled=1, disabled=0
  echo "$FW_TXT" | grep -qi "enabled" && FW_NUM=1
  echo "$FW_TXT" | grep -qi "disabled" && FW_NUM=0
fi
note "${FW_NUM:-unknown}"
FW_OK=1
[ "$FW_NUM" = "1" ] || [ "$FW_NUM" = "2" ] || FW_OK=0

# 3) Software updates
section "Checking for software updates (may take a minute)"
SWU_OUT="$(/usr/sbin/softwareupdate -l 2>&1)"
note "$SWU_OUT"
UPDATES_PENDING=0
echo "$SWU_OUT" | grep -qi "recommended" && UPDATES_PENDING=1

# 4) Disk usage
section "Disk usage (/)"
df -h / | tee -a "$LOG_FILE"

# 5) Logged-in users
section "Logged-in users"
who | tee -a "$LOG_FILE"

# 6) SIP
section "System Integrity Protection (SIP)"
SIP_OUT="$(/usr/bin/csrutil status 2>&1)"
note "$SIP_OUT"
SIP_OK=1
echo "$SIP_OUT" | grep -qi "enabled" || SIP_OK=0

# 7) Gatekeeper
section "Gatekeeper"
GK_OUT="$(/usr/sbin/spctl --status 2>&1)"
note "$GK_OUT"
GK_OK=1
echo "$GK_OUT" | grep -qi "assessments enabled" || GK_OK=0

# 8) Uptime/load
section "Uptime and load"
uptime | tee -a "$LOG_FILE"

# --- Alerts (macOS notifications) ---
ALERTS=()
[ $FV_OK -eq 0 ] && ALERTS+=("FileVault is OFF")
[ $FW_OK -eq 0 ] && ALERTS+=("Firewall is OFF")
[ $SIP_OK -eq 0 ] && ALERTS+=("SIP is DISABLED")
[ $GK_OK -eq 0 ] && ALERTS+=("Gatekeeper is DISABLED")
[ $UPDATES_PENDING -eq 1 ] && ALERTS+=("System updates available")

if [ ${#ALERTS[@]} -gt 0 ]; then
  section "ALERTS"
  for a in "${ALERTS[@]}"; do
    note "⚠️  $a"
  done
  # Send one concise notification
  notify "Security Audit Alerts" "$(printf '%s; ' "${ALERTS[@]}")"
else
  section "ALERTS"
  note "✅ No critical issues detected."
fi

echo "" | tee -a "$LOG_FILE"
echo "===== Audit Complete =====" | tee -a "$LOG_FILE"
echo "Log saved to: $LOG_FILE"
