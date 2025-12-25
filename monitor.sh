#!/bin/bash
LOG="system_metrics.log"

# Capture Metrics
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}' | awk '{printf "%.1f%%", $1}')
# Get Temperature from thermal_zone0
CPU_TEMP=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null | awk '{printf "%.1f°C", $1/1000}')
[ -z "$CPU_TEMP" ] && CPU_TEMP="N/A" # Fallback if sensor is hidden

MEM_INFO=$(free -m | awk '/Mem:/ {print $3 "/" $2 " MB"}')
DISK_INFO=$(df -h / | awk 'NR==2 {print $3 " used of " $2}')

# Write to Log (Mirroring your terminal screenshot format)
echo "------------------------------------" >> "$LOG"
echo "[$TIMESTAMP] Starting Collection..." >> "$LOG"
echo "[$TIMESTAMP] CPU User Usage: $CPU_USAGE" >> "$LOG"
echo "[$TIMESTAMP] CPU Temperature: $CPU_TEMP" >> "$LOG"
echo "[$TIMESTAMP] Memory Usage: $MEM_INFO" >> "$LOG"
echo "[$TIMESTAMP] Disk Usage (Root): $DISK_INFO" >> "$LOG"
echo "[$TIMESTAMP] Collection Complete." >> "$LOG"
