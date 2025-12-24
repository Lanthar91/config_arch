#!/bin/bash

# CPU Bars Script for IRIX Waybar
# Shows 8 vertical bars representing CPU core usage

# Unicode blocks for vertical bars
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# Read CPU stats
read -ra cpu_stats < <(grep '^cpu[0-9]' /proc/stat | awk '{print ($2+$3+$4), ($2+$3+$4+$5)}')

# Calculate usage for each core
bars=""
tooltip="CPU Cores:\n"
total_usage=0
core_count=0

for ((i=0; i<${#cpu_stats[@]}; i+=2)); do
    core=$((i/2))

    # Get current stats
    active=${cpu_stats[i]}
    total=${cpu_stats[i+1]}

    # Read previous stats
    prev_file="/tmp/waybar_cpu_core${core}"
    if [ -f "$prev_file" ]; then
        read prev_active prev_total < "$prev_file"

        # Calculate delta
        active_delta=$((active - prev_active))
        total_delta=$((total - prev_total))

        if [ $total_delta -gt 0 ]; then
            usage=$((active_delta * 100 / total_delta))
        else
            usage=0
        fi
    else
        usage=0
    fi

    # Save current stats for next iteration
    echo "$active $total" > "$prev_file"

    # Select bar character based on usage
    index=$((usage * 8 / 100))
    [ $index -gt 7 ] && index=7
    bars="${bars}${BLOCKS[$index]}"

    tooltip="${tooltip}Core ${core}: ${usage}%\n"
    total_usage=$((total_usage + usage))
    core_count=$((core_count + 1))
done

# Calculate average
if [ $core_count -gt 0 ]; then
    avg_usage=$((total_usage / core_count))
else
    avg_usage=0
fi

# Output JSON for waybar
echo "{\"text\":\"CPU:$bars\",\"tooltip\":\"$tooltip\",\"class\":\"cpu-bars\",\"percentage\":$avg_usage}"
