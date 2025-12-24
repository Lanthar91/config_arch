#!/bin/bash

# Disk Write Bar Script
BLOCKS=("▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")

index=1
bar="${BLOCKS[$index]}"

echo "{\"text\":\"WR:$bar\",\"tooltip\":\"Disk Write\",\"percentage\":12}"
