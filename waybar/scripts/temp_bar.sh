#!/bin/bash

# Temperature Bar Script
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# Try to read CPU temperature
if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
    temp=$(cat /sys/class/thermal/thermal_zone0/temp)
    temp_c=$((temp / 1000))
else
    temp_c=0
fi

# Calculate bar (assuming max 100°C)
usage=$((temp_c > 100 ? 100 : temp_c))
index=$((usage * 8 / 100))
[ $index -gt 7 ] && index=7
bar="${BLOCKS[$index]}"

# Cat warning if too hot! 🐱
if [ $temp_c -gt 80 ]; then
    cat_warn=" 🐱"
else
    cat_warn=""
fi

echo "{\"text\":\"TMP:$bar$cat_warn\",\"tooltip\":\"Temperature: ${temp_c}°C\",\"percentage\":$usage}"
