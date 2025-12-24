#!/bin/bash

# Process Count Bar Script
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# Count processes
procs=$(ps aux | wc -l)

# Scale to percentage (assume max 500 processes)
max_procs=500
usage=$((procs * 100 / max_procs))
[ $usage -gt 100 ] && usage=100

index=$((usage * 8 / 100))
[ $index -gt 7 ] && index=7
bar="${BLOCKS[$index]}"

echo "{\"text\":\"PRC:$bar\",\"tooltip\":\"Processes: $procs\",\"percentage\":$usage}"
