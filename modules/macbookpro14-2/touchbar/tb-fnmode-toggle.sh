#!/bin/sh
f=/sys/bus/hid/drivers/apple-ib-touchbar/0003:1D6B:0301.0002/fnmode
cur=$(cat "$f")
if [ "$cur" = "1" ]; then echo 0 > "$f"; else echo 1 > "$f"; fi
