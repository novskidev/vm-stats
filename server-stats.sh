#!/bin/bash

# server-stats.sh
# Basic Linux Server Performance Stats

echo "========================================="
echo "      SERVER PERFORMANCE STATISTICS"
echo "========================================="
echo ""

# Hostname
echo "Hostname: $(hostname)"

# OS Version
if [ -f /etc/os-release ]; then
  echo "OS: $(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')"
fi

# Uptime
echo "Uptime: $(uptime -p)"

# Load Average
echo "Load Average: $(uptime | awk -F'load average:' '{ print $2 }')"

# Logged in users
echo "Logged In Users: $(who | wc -l)"

echo ""
echo "========================================="
echo "CPU USAGE"
echo "========================================="

# CPU Usage
CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d. -f1)
CPU_USAGE=$((100 - CPU_IDLE))

echo "Total CPU Usage: ${CPU_USAGE}%"

echo ""
echo "========================================="
echo "MEMORY USAGE"
echo "========================================="

# Memory Usage
MEM_TOTAL=$(free -m | awk '/Mem:/ {print $2}')
MEM_USED=$(free -m | awk '/Mem:/ {print $3}')
MEM_FREE=$(free -m | awk '/Mem:/ {print $4}')
MEM_PERCENT=$(free | awk '/Mem:/ {printf("%.2f"), $3/$2 * 100.0}')

echo "Total Memory: ${MEM_TOTAL} MB"
echo "Used Memory : ${MEM_USED} MB"
echo "Free Memory : ${MEM_FREE} MB"
echo "Memory Usage: ${MEM_PERCENT}%"

echo ""
echo "========================================="
echo "DISK USAGE"
echo "========================================="

# Disk Usage
df -h --total | grep 'total' | awk '
{
    print "Total Disk: " $2
    print "Used Disk : " $3
    print "Free Disk : " $4
    print "Disk Usage: " $5
}'

echo ""
echo "========================================="
echo "TOP 5 PROCESSES BY CPU USAGE"
echo "========================================="

ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%cpu | head -n 6

echo ""
echo "========================================="
echo "TOP 5 PROCESSES BY MEMORY USAGE"
echo "========================================="

ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%mem | head -n 6

echo ""
echo "========================================="
echo "FAILED LOGIN ATTEMPTS"
echo "========================================="

if [ -f /var/log/auth.log ]; then
  grep "Failed password" /var/log/auth.log | tail -5
elif [ -f /var/log/secure ]; then
  grep "Failed password" /var/log/secure | tail -5
else
  echo "Auth log file not found."
fi

echo ""
echo "========================================="
echo "END OF REPORT"
echo "========================================="
