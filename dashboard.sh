#!/bin/bash

while true; do
    CHOICE=$(dialog --clear --title "System Monitor" \
    --menu "Select an option:" 16 55 5 \
    "1" "Run Health Check (Collect Data)" \
    "2" "View Logs (Terminal)" \
    "3" "Open Live Stacer Dashboard" \
    "4" "Clear All Logs" \
    "5" "Exit" 2>&1 >/dev/tty)

    clear
    case $CHOICE in
        1) ./monitor.sh; dialog --msgbox "Data logged." 6 40 ;;
        2) [ -f system_metrics.log ] && dialog --textbox system_metrics.log 20 60 || dialog --msgbox "No logs." 6 40 ;;
        3) ./report.sh; explorer.exe report.html; dialog --infobox "Opening Dashboard..." 3 40; sleep 2 ;;
        4) > system_metrics.log; dialog --msgbox "Logs cleared!" 6 40 ;;
        5) break ;;
    esac
done
