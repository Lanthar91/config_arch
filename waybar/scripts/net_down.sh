#!/bin/bash

# Network Download Bar Script
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# Get main network interface (skip lo)
iface=$(ip route | grep '^default' | awk '{print $5}' | head -n1)
[ -z "$iface" ] && iface="eth0"

# Read current RX bytes
rx_file="/sys/class/net/$iface/statistics/rx_bytes"
if [ -f "$rx_file" ]; then
    rx_bytes=$(cat "$rx_file")
else
    echo "{\"text\":\"DN:─\",\"tooltip\":\"No network\",\"percentage\":0}"
    exit 0
fi

# Read previous value
prev_file="/tmp/waybar_net_rx"
if [ -f "$prev_file" ]; then
    prev_rx=$(cat "$prev_file")
    delta=$((rx_bytes - prev_rx))

    # Convert to KB/s
    speed_kbps=$((delta / 1024))

    # Scale to percentage (max 10 MB/s = 10240 KB/s)
    max_kbps=10240
    usage=$((speed_kbps * 100 / max_kbps))
    [ $usage -gt 100 ] && usage=100
else
    speed_kbps=0
    usage=0
fi

# Save current value
echo "$rx_bytes" > "$prev_file"

# Select bar
index=$((usage * 8 / 100))
[ $index -gt 7 ] && index=7
bar="${BLOCKS[$index]}"

echo "{\"text\":\"DN:$bar\",\"tooltip\":\"Download: ${speed_kbps} KB/s\",\"percentage\":$usage}"
