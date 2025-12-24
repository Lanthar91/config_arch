#!/bin/bash

# Network Upload Bar Script
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# Get main network interface
iface=$(ip route | grep '^default' | awk '{print $5}' | head -n1)
[ -z "$iface" ] && iface="eth0"

# Read current TX bytes
tx_file="/sys/class/net/$iface/statistics/tx_bytes"
if [ -f "$tx_file" ]; then
    tx_bytes=$(cat "$tx_file")
else
    echo "{\"text\":\"UP:─\",\"tooltip\":\"No network\",\"percentage\":0}"
    exit 0
fi

# Read previous value
prev_file="/tmp/waybar_net_tx"
if [ -f "$prev_file" ]; then
    prev_tx=$(cat "$prev_file")
    delta=$((tx_bytes - prev_tx))
    speed_kbps=$((delta / 1024))

    max_kbps=10240
    usage=$((speed_kbps * 100 / max_kbps))
    [ $usage -gt 100 ] && usage=100
else
    speed_kbps=0
    usage=0
fi

echo "$tx_bytes" > "$prev_file"

index=$((usage * 8 / 100))
[ $index -gt 7 ] && index=7
bar="${BLOCKS[$index]}"

echo "{\"text\":\"UP:$bar\",\"tooltip\":\"Upload: ${speed_kbps} KB/s\",\"percentage\":$usage}"
