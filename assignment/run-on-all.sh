#!/bin/bash
#
# run-on-all.sh — run any command/script on multiple servers over SSH
#
# Usage:
#   ./run-on-all.sh "command to run"
#   ./run-on-all.sh -f hosts.txt "command to run"
#   ./run-on-all.sh -s script.sh
#   echo "some command" | ./run-on-all.sh -
#
# Examples:
#   ./run-on-all.sh "sudo apt update && sudo apt upgrade -y"
#   ./run-on-all.sh "sudo ufw status verbose"
#   ./run-on-all.sh -s setup-node.sh
#   ./run-on-all.sh -p "sudo ufw allow 6443/tcp"   # run in parallel
#
set -uo pipefail

# ---- Default server list (edit this, or use -f to point at a file) ----
SERVERS=(
  "31.22.104.56"
  "95.133.253.146"
  "95.133.253.118"
  "95.133.253.112"
  "95.133.253.88"
  "95.133.253.81"
)

USER="root"
SSH_KEY=""
PARALLEL=false
HOSTS_FILE=""
SCRIPT_FILE=""
SSH_OPTS="-o StrictHostKeyChecking=accept-new -o ConnectTimeout=10"

usage() {
  cat <<EOF
Usage: $0 [options] "command"
       $0 [options] -s path/to/script.sh
       command-producing-something | $0 [options] -

Options:
  -f FILE     Read server list from FILE (one host per line, # comments ok)
              Overrides the built-in SERVERS array.
  -u USER     SSH user (default: root)
  -i KEYFILE  SSH private key to use (default: your ssh-agent / default key)
  -s FILE     Run a local script FILE on each remote host (copied via SSH, not scp)
  -p          Run in parallel instead of sequentially
  -h          Show this help

Examples:
  $0 "sudo apt update && sudo apt upgrade -y"
  $0 -f hosts.txt -u ubuntu "uptime"
  $0 -s setup-node.sh
  $0 -p "sudo ufw allow from 10.0.0.0/8 to any port 6443 proto tcp"
EOF
  exit 1
}

# ---- Parse options ----
while getopts "f:u:i:s:ph" opt; do
  case "$opt" in
    f) HOSTS_FILE="$OPTARG" ;;
    u) USER="$OPTARG" ;;
    i) SSH_KEY="$OPTARG" ;;
    s) SCRIPT_FILE="$OPTARG" ;;
    p) PARALLEL=true ;;
    h) usage ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))

# ---- Load server list from file if given ----
if [ -n "$HOSTS_FILE" ]; then
  [ -f "$HOSTS_FILE" ] || { echo "Hosts file not found: $HOSTS_FILE" >&2; exit 1; }
  mapfile -t SERVERS < <(grep -vE '^\s*(#|$)' "$HOSTS_FILE")
fi

if [ "${#SERVERS[@]}" -eq 0 ]; then
  echo "No servers configured. Edit the SERVERS array or pass -f hosts.txt" >&2
  exit 1
fi

# ---- Build the SSH key flag, if provided ----
KEY_FLAG=()
[ -n "$SSH_KEY" ] && KEY_FLAG=(-i "$SSH_KEY")

# ---- Determine what to run ----
if [ -n "$SCRIPT_FILE" ]; then
  [ -f "$SCRIPT_FILE" ] || { echo "Script file not found: $SCRIPT_FILE" >&2; exit 1; }
  CMD="$(cat "$SCRIPT_FILE")"
elif [ "${1:-}" = "-" ]; then
  CMD="$(cat -)"
elif [ -n "${1:-}" ]; then
  CMD="$1"
else
  usage
fi

run_one() {
  local server="$1"
  echo "================================"
  echo "== $server =="
  echo "================================"
  if ssh "${KEY_FLAG[@]}" $SSH_OPTS "$USER@$server" "$CMD"; then
    echo "[OK] $server"
  else
    echo "[FAILED] $server (exit $?)" >&2
  fi
  echo
}

# ---- Execute ----
if [ "$PARALLEL" = true ]; then
  pids=()
  for server in "${SERVERS[@]}"; do
    run_one "$server" &
    pids+=($!)
  done
  for pid in "${pids[@]}"; do
    wait "$pid"
  done
else
  for server in "${SERVERS[@]}"; do
    run_one "$server"
  done
fi

echo "Done on all ${#SERVERS[@]} server(s)."