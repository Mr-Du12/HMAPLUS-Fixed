#!/system/bin/sh
# UID 内核隐藏（合并自 fgetpriority v0.0.7）
# 内核模块 hook getpriority，策略由 fgp-sync 守护进程从 HMA 配置同步下发
set -eu
MODDIR=${0%/*}
ID=HMAPLUS
STORE=/data/adb/HMAPLUS
CONF="$STORE/uid.conf"
KO="$MODDIR/ko/fgetpriority.ko"
SYNC_BIN="$MODDIR/bin/fgp-sync"
SYNC_STATE=/data/adb/modules/fgetpriority
LOG_FILE="$MODDIR/webroot/hmaplusa_log.txt"
LOG_MAX_LINES=200

export PATH=/system/bin:/system/xbin:/data/adb/magisk:/data/adb/ksu/bin:$PATH

log_write() {
    log_level=$1
    shift
    [ -d "$MODDIR/webroot" ] || { mkdir -p "$MODDIR/webroot"; chmod 755 "$MODDIR/webroot"; }
    printf '[%s] [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$log_level" "$*" >> "$LOG_FILE" 2>/dev/null || return 0
    chmod 666 "$LOG_FILE" 2>/dev/null || true
    log_lines=$(wc -l < "$LOG_FILE" 2>/dev/null | tr -d ' ')
    if [ -n "$log_lines" ] && [ "$log_lines" -gt "$LOG_MAX_LINES" ]; then
        tail -n "$LOG_MAX_LINES" "$LOG_FILE" > "$LOG_FILE.tmp" 2>/dev/null \
            && mv -f "$LOG_FILE.tmp" "$LOG_FILE"
        chmod 666 "$LOG_FILE" 2>/dev/null || true
    fi
}

ensure_conf() {
    [ "$(id -u)" = 0 ] || { echo '需要模块管理器的 Root 接口' >&2; exit 1; }
    mkdir -p "$STORE"
    chmod 700 "$STORE" 2>/dev/null || true
    if [ ! -f "$CONF" ]; then
        printf 'enabled=0\n' > "$CONF"
        chmod 600 "$CONF"
    fi
    case "$(head -n 1 "$CONF")" in
        enabled=0|enabled=1) ;;
        *)
            printf 'enabled=0\n' > "$CONF"
            chmod 600 "$CONF"
            log_write ERROR 'UID内核隐藏配置无效，已重置为关闭'
            ;;
    esac
}

is_loaded() {
    lsmod 2>/dev/null | grep -q '^fgetpriority'
}

is_supported() {
    [ -f "$KO" ]
}

start_sync() {
    [ -x "$SYNC_BIN" ] || return 0
    is_loaded || return 0
    [ -n "$(pidof fgp-sync 2>/dev/null)" ] && return 0
    mkdir -p "$SYNC_STATE" 2>/dev/null
    chmod 755 "$SYNC_STATE" 2>/dev/null || true
    "$SYNC_BIN" --daemon >/dev/null 2>&1 &
    sleep 1
    if [ -n "$(pidof fgp-sync 2>/dev/null)" ]; then
        log_write UID "UID 策略同步已启动 · $("$SYNC_BIN" --status 2>&1 | tr '\n' ' ' | cut -c1-160)"
    else
        log_write ERROR "UID 策略同步启动失败 · $("$SYNC_BIN" --status 2>&1 | tr '\n' ' ' | cut -c1-160)"
    fi
}

stop_sync() {
    [ -n "$(pidof fgp-sync 2>/dev/null)" ] || return 0
    pkill -15 -x fgp-sync 2>/dev/null || true
    sleep 1
    pkill -9 -x fgp-sync 2>/dev/null || true
}

load_module() {
    is_supported || return 2
    if is_loaded; then
        start_sync
        return 0
    fi
    kptr_set=$(cat /proc/sys/kernel/kptr_restrict 2>/dev/null || echo 0)
    echo 1 > /proc/sys/kernel/kptr_restrict 2>/dev/null || true
    addr=$(grep ' kallsyms_lookup_name$' /proc/kallsyms 2>/dev/null | awk '{print "0x"$1}' | head -n 1)
    echo "$kptr_set" > /proc/sys/kernel/kptr_restrict 2>/dev/null || true
    [ -n "$addr" ] || return 3
    if insmod "$KO" kallsyms_lookup_name_fn="$addr" 2>/dev/null; then
        :
    elif command -v ksud >/dev/null 2>&1 && ksud insmod "$KO" kallsyms_lookup_name_fn="$addr" 2>/dev/null; then
        :
    else
        return 1
    fi
    is_loaded || return 1
    start_sync
    return 0
}

unload_module() {
    is_loaded || return 0
    stop_sync
    rmmod fgetpriority 2>/dev/null || return 1
    ! is_loaded
}

module_version() {
    sed -n 's/^version=//p' "$MODDIR/module.prop" 2>/dev/null | head -n 1
}

kmi_name() {
    cat "$MODDIR/ko/kmi" 2>/dev/null | head -n 1
}

status() {
    enabled=false; [ "$(head -n 1 "$CONF")" = enabled=1 ] && enabled=true
    loaded=false; is_loaded && loaded=true
    supported=false; is_supported && supported=true
    version=$(module_version)
    kernel=$(uname -r 2>/dev/null || echo unknown)
    kmi=$(kmi_name)
    printf '{"enabled":%s,"loaded":%s,"supported":%s,"kernel":"%s","module":"%s","version":"%s"}\n' \
        "$enabled" "$loaded" "$supported" "$kernel" "${kmi:-unknown}" "${version:-unknown}"
}

case "${1:-status}" in
    ensure) ensure_conf ;;
    status) ensure_conf; status ;;
    init)
        ensure_conf
        if [ "$(head -n 1 "$CONF")" = enabled=1 ]; then
            rc=0
            load_module || rc=$?
            if [ "$rc" -eq 0 ]; then
                log_write UID '开机已加载 UID 内核隐藏'
            elif [ "$rc" -eq 2 ]; then
                log_write ERROR '当前内核没有匹配的 UID 内核模块，未加载'
            else
                log_write ERROR 'UID 内核模块加载失败，请检查内核兼容性'
            fi
        fi
        ;;
    save)
        ensure_conf
        enable=${2:-}
        case "$enable" in
            0|1) ;;
            *) echo '参数无效' >&2; exit 1 ;;
        esac
        if [ "$enable" = 1 ]; then
            if ! is_supported; then
                log_write ERROR '当前内核没有匹配的 UID 内核模块，开启已取消'
                echo '当前内核没有匹配的 UID 内核模块' >&2
                exit 1
            fi
            printf 'enabled=1\n' > "$CONF"
            if load_module; then
                log_write UID '已开启 UID 内核隐藏'
            else
                log_write ERROR 'UID 内核模块加载失败，请检查内核兼容性'
                echo '内核模块加载失败' >&2
                exit 1
            fi
        else
            printf 'enabled=0\n' > "$CONF"
            if unload_module; then
                log_write UID '已关闭 UID 内核隐藏'
            else
                log_write ERROR 'UID 内核模块卸载失败，重启后不再加载'
                echo '内核模块卸载失败，已关闭开机加载' >&2
                exit 1
            fi
        fi
        status ;;
    diag)
        set +e
        echo "内核: $(uname -r)"
        echo "KMI : $(kmi_name)"
        echo "ko  : $([ -f "$KO" ] && echo "存在 $(du -h "$KO" | cut -f1)" || echo 缺失)"
        echo "加载: $(is_loaded && echo 是 || echo 否)"
        echo "守护: $(pidof fgp-sync 2>/dev/null || echo 未运行)"
        echo "状态目录: $([ -d "$SYNC_STATE" ] && echo 存在 || echo 缺失)"
        echo "--- sync status ---"
        "$SYNC_BIN" --status 2>&1 | head -20
        echo "--- sync dump ---"
        "$SYNC_BIN" --dump 2>&1 | head -20
        echo "--- dmesg ---"
        dmesg 2>/dev/null | grep -i fgetpriority | tail -15
        echo "--- 配置 ---"
        ls -d /data/misc/*hide_my_applist* 2>/dev/null
        ;;
    *) echo '未知操作' >&2; exit 1 ;;
esac
