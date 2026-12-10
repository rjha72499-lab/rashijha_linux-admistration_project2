#!/usr/bin/env bash
# Project 2: Network Troubleshooting and Diagnostics
set -u
umask 077
LOG_DIR="${NETWORK_LOG_DIR:-$HOME/network_reports}"
mkdir -p -- "$LOG_DIR" || exit 1
REPORT="$LOG_DIR/network_$(date +%Y%m%d_%H%M%S)_$$.log"
: > "$REPORT" || exit 1
say() { printf '%s\n' "$*" | tee -a "$REPORT"; }
run_check() {
    local advice="$1"; shift
    say "[$(date '+%F %T')] $*"
    if ! command -v "$1" >/dev/null 2>&1; then
        say "ERROR: $1 is not installed. Install the required package."
        return 1
    fi
    timeout 25 "$@" 2>&1 | tee -a "$REPORT"
    local rc=${PIPESTATUS[0]}
    if (( rc != 0 )); then
        say "ERROR: exit status $rc. $advice"
        return 1
    fi
    say "Command completed. Review output for diagnostic details."
}
get_host() {
    read -rp 'Enter hostname or IP address: ' HOST || return 1
    if [[ ! "$HOST" =~ ^[A-Za-z0-9:][A-Za-z0-9.:-]*$ ]]; then
        say 'Invalid hostname/IP. Enter a hostname or IP only (no URL).'
        return 1
    fi
}
connectivity() { run_check 'Check interface, gateway, routing and firewall; ICMP may be blocked.' ping -c 4 -W 2 "$1"; }
route_test() { run_check 'Check routing; routers may suppress traceroute replies.' traceroute -m 12 -q 1 -w 1 "$1"; }
dns_test() {
    run_check 'Check DNS server, /etc/resolv.conf and hostname spelling.' nslookup "$1"
    run_check 'Check DNS status (NXDOMAIN, SERVFAIL or timeout), resolver and network.' dig +time=2 +tries=1 "$1"
    say 'Note: dig may exit successfully even when the DNS response says NXDOMAIN or SERVFAIL.'
}
ip_config() {
    run_check 'Check whether interfaces are UP and have an IP address.' ip addr
    run_check 'Check the default route and gateway.' ip route
    if command -v ifconfig >/dev/null 2>&1; then run_check 'Check interface configuration.' ifconfig -a; fi
}
port_check() {
    run_check 'Check listening sockets and service configuration.' ss -tuln
    if command -v netstat >/dev/null 2>&1; then run_check 'Check listening ports.' netstat -tuln; fi
    say 'These commands list local listening ports; they do not prove remote reachability.'
}
say "Network diagnostic report: $REPORT"
while true; do
    cat <<'MENU'

========== NETWORK TROUBLESHOOTING ==========
1. Test connectivity (ping)
2. Trace network route (traceroute)
3. DNS resolution (nslookup and dig)
4. View IP configuration and routes
5. Diagnose listening ports (ss and netstat)
6. Run all diagnostics
7. View saved report
8. Exit
MENU
    read -rp 'Choose an option: ' choice || break
    case "$choice" in
        1) get_host && connectivity "$HOST" ;;
        2) get_host && route_test "$HOST" ;;
        3) get_host && dns_test "$HOST" ;;
        4) ip_config ;;
        5) port_check ;;
        6) if get_host; then ip_config; connectivity "$HOST"; route_test "$HOST"; dns_test "$HOST"; port_check; fi ;;
        7) cat -- "$REPORT" ;;
        8) say "Report saved: $REPORT"; break ;;
        *) say 'Invalid choice. Select 1-8.' ;;
    esac
done
