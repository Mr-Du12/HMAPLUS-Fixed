#!/system/bin/sh
# 清理历史版本可能留下的 UID 内核模块与守护进程
pkill -9 -x fgp-sync 2>/dev/null
if lsmod 2>/dev/null | grep -q '^fgetpriority'; then
    rmmod fgetpriority 2>/dev/null
fi
