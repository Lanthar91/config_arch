#!/bin/bash

# SWAP Bar Script
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# Read swap info
swap_total=$(grep SwapTotal /proc/meminfo | awk '{print $2}')
swap_free=$(grep SwapFree /proc/meminfo | awk '{print $2}')

if [ $swap_total -eq 0 ]; then
    echo "{\"text\":\"SWP:─\",\"tooltip\":\"No swap configured\",\"percentage\":0}"
    exit 0
fi

# Calculate usage
swap_used=$((swap_total - swap_free))
usage=$((swap_used * 100 / swap_total))

# Select bar
index=$((usage * 8 / 100))
[ $index -gt 7 ] && index=7
bar="${BLOCKS[$index]}"

# Format sizes
swap_used_gb=$(awk "BEGIN {printf \"%.1f\", $swap_used/1024/1024}")
swap_total_gb=$(awk "BEGIN {printf \"%.1f\", $swap_total/1024/1024}")

echo "{\"text\":\"SWP:$bar\",\"tooltip\":\"Swap: ${swap_used_gb}G / ${swap_total_gb}G (${usage}%)\",\"percentage\":$usage}"
