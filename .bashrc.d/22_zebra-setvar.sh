# Query a Zebra printer's full SGD config (allcv) via raw port 9100.
# Usage: zebra_allcv <ip|hostname> [timeout_seconds]
#        zebra_allcv 10.10.99.13        | grep -i snmp
zebra_allcv() {
    local host="${1:?Usage: zebra_allcv <ip|hostname> [timeout_seconds]}"
    local wait="${2:-5}"

    command -v nc >/dev/null || { echo "netcat (nc) not installed" >&2; return 1; }

    printf '! U1 getvar "allcv"\r\n' \
        | nc -w "$wait" "$host" 9100
}

# Send arbitrary SGD commands to a Zebra printer and show the response.
# Usage: zebra_sgd <ip|hostname> 'getvar "ip.snmp.enable"' [more commands...]
# Send SGD commands to a Zebra printer (raw port 9100) and print labeled results.
# Usage:
#   zebra_sgd <ip|hostname> 'getvar "ip.snmp.enable"' [...more commands...]
#   zebra_sgd 10.10.99.13 'setvar "ip.udp.enable" "on"' 'do "device.reset" ""'
zebra_sgd() {
    local host="${1:?Usage: zebra_sgd <ip|hostname> <sgd_command> [...]}"
    shift

    if ! command -v nc >/dev/null 2>&1; then
        echo "ERROR: netcat (nc) is not installed - cannot talk to the printer." >&2
        return 1
    fi

    local cmd payload=""
    for cmd in "$@"; do
        payload+="! U1 ${cmd}\r\n"
    done

    echo ">>> Connecting to Zebra printer at ${host}:9100 ..."
    local response
    response=$(printf '%b' "$payload" | nc -w 5 "$host" 9100)
    local rc=$?

    if [[ $rc -ne 0 ]]; then
        echo "ERROR: connection to ${host}:9100 failed (exit code $rc)." >&2
        echo "       Is the printer powered on and reachable? Ping it: ping -c1 $host" >&2
        return $rc
    fi

    if [[ -z "$response" ]]; then
        echo ">>> No output received."
        echo "    This is NORMAL for 'setvar' and 'do' commands (they return nothing)."
        echo "    For 'getvar' commands this usually means the printer was mid-reboot"
        echo "    (e.g. right after 'device.reset'). Wait ~30 seconds and try again."
        return 0
    fi

    # Print each response line with a label
    local i=1
    while IFS= read -r line; do
        echo "<<< Command $i (${!cmd_array[$i]:-see input}) returned: $line"
        ((i++))
    done <<< "$response"
}

# Read a single SGD variable with a verbose, labeled output.
# Usage: zebra_get <ip|hostname> <variable>
# Example: zebra_get 10.10.99.13 ip.snmp.get_community_name
zebra_get() {
    local host="${1:?Usage: zebra_get <ip|hostname> <variable>}"
    local var="${2:?Usage: zebra_get <ip|hostname> <variable> - e.g. ip.snmp.enable}"

    local value
    value=$(printf '! U1 getvar "%s"\r\n' "$var" | nc -w 5 "$host" 9100)

    if [[ -z "$value" ]]; then
        echo "Variable '$var' on $host: NO RESPONSE (printer unreachable or rebooting)."
        return 1
    fi

    if [[ "$value" == "*" ]]; then
        echo "Variable '$var' on $host is set to: * (masked by firmware - actual value hidden)"
        echo "Hint: set it explicitly with:"
        echo "  zebra_sgd $host 'setvar \"$var\" \"public\"' 'do \"device.reset\" \"\"'"
    else
        echo "Variable '$var' on $host is set to: $value"
    fi
}
