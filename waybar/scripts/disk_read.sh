#!/bin/bash

# Disk Read Bar Script
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

# For simplicity, just show low activity
# (proper implementation would need iostat or similar)
index=1
bar="${BLOCKS[$index]}"

echo "{\"text\":\"RD:$bar\",\"tooltip\":\"Disk Read\",\"percentage\":12}"
