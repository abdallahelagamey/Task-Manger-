#!/bin/bash
OUT="report.html"
LOG="system_metrics.log"

# 1. LIVE DATA COLLECTION
CPU_VAL=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}' | awk '{printf "%d", $1}')
MEM_USED=$(free -m | awk '/Mem:/ {print $3}')
MEM_TOTAL=$(free -m | awk '/Mem:/ {print $2}')

# Calculations for the Stacer Gauges
CPU_OFF=$(awk "BEGIN {print 157 - (157 * $CPU_VAL / 100)}")
MEM_PERC=$(awk "BEGIN {printf \"%d\", ($MEM_USED/$MEM_TOTAL)*100}")
MEM_OFF=$(awk "BEGIN {print 157 - (157 * $MEM_PERC / 100)}")

# 2. READ LOGS FOR GUI OUTPUT
# This reads the last 10 lines of the log file for the table
LOG_CONTENT=$(tail -n 10 "$LOG" 2>/dev/null | sed 's/$/<br>/' | awk '{print "<tr><td>" $0 "</td></tr>"}')

cat <<EOF > "$OUT"
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta http-equiv="refresh" content="3">
    <style>
        :root { --bg: #1e252b; --card: #282c34; --blue: #52afef; --green: #27c93f; --orange: #ffbd2e; }
        body { background: var(--bg); color: #abb2bf; font-family: sans-serif; padding: 20px; }
        .window { background: var(--card); border-radius: 12px; max-width: 900px; margin: auto; overflow: hidden; box-shadow: 0 10px 30px rgba(0,0,0,0.5); }
        .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; padding: 20px; }
        .card { background: #21252b; padding: 15px; border-radius: 8px; text-align: center; border: 1px solid #3e4451; }
        .gauge { width: 140px; height: 70px; }
        .ring-bg { fill: none; stroke: #3e4451; stroke-width: 10; }
        .ring-fill { fill: none; stroke-width: 10; stroke-linecap: round; stroke-dasharray: 157; transition: 1s ease; }
        .log-box { background: #1b1e23; margin: 20px; padding: 15px; border-radius: 8px; font-family: monospace; font-size: 11px; color: #98c379; height: 150px; overflow-y: auto; border: 1px solid #3e4451; }
    </style>
</head>
<body>
<div class="window">
    <div style="padding: 15px; background: #21252b; border-bottom: 1px solid #3e4451; font-weight: bold; color: var(--blue);">STACER REAL-TIME MONITOR</div>
    <div class="grid">
        <div class="card">
            <h4 style="color: var(--green)">CPU</h4>
            <svg class="gauge" viewBox="0 0 120 60"><path class="ring-bg" d="M 10 60 A 50 50 0 0 1 110 60" /><path class="ring-fill" style="stroke: var(--green); stroke-dashoffset: $CPU_OFF;" d="M 10 60 A 50 50 0 0 1 110 60" /></svg>
            <div style="font-size: 20px; font-weight: bold;">$CPU_VAL%</div>
        </div>
        <div class="card">
            <h4 style="color: var(--orange)">MEMORY</h4>
            <svg class="gauge" viewBox="0 0 120 60"><path class="ring-bg" d="M 10 60 A 50 50 0 0 1 110 60" /><path class="ring-fill" style="stroke: var(--orange); stroke-dashoffset: $MEM_OFF;" d="M 10 60 A 50 50 0 0 1 110 60" /></svg>
            <div style="font-size: 14px;">$MEM_USED MB / $MEM_TOTAL MB</div>
        </div>
    </div>
    <div style="padding-left: 20px; font-size: 12px; color: var(--blue);">TERMINAL LOG MIRROR:</div>
    <div class="log-box">
        <table>$LOG_CONTENT</table>
    </div>
</div>
</body>
</html>
EOF
