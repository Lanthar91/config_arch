#!/bin/bash

# RAM Bar Script
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# Read memory info
mem_total=$(grep MemTotal /proc/meminfo | awk '{print $2}')
mem_available=$(grep MemAvailable /proc/meminfo | awk '{print $2}')

# Calculate usage
mem_used=$((mem_total - mem_available))
usage=$((mem_used * 100 / mem_total))

# Select bar
index=$((usage * 8 / 100))
[ $index -gt 7 ] && index=7
bar="${BLOCKS[$index]}"

# Format sizes
mem_used_gb=$(awk "BEGIN {printf \"%.1f\", $mem_used/1024/1024}")
mem_total_gb=$(awk "BEGIN {printf \"%.1f\", $mem_total/1024/1024}")

echo "{\"text\":\"RAM:$bar\",\"tooltip\":\"RAM: ${mem_used_gb}G / ${mem_total_gb}G (${usage}%)\",\"percentage\":$usage}"
