#!/usr/bin/env bash
# Lab12：停止并移除 DNS 探针单元，还原链路 DNS、drop-in 配置与 systemd-resolved。
# 保留 /var/log/course-dns.log、journal 与 syslog 中的历史日志用于复盘。
set -euo pipefail

LAB_NAME="Lab12"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lablib.sh"

need_root
require_command systemctl

systemctl disable --now course-dns-probe.timer 2>/dev/null || true
systemctl stop course-dns-probe.service 2>/dev/null || true
systemctl reset-failed course-dns-probe.service 2>/dev/null || true

IFACE="$(cat "$STATE_DIR/iface" 2>/dev/null || true)"
if [ -n "$IFACE" ] && command -v resolvectl >/dev/null 2>&1; then
  resolvectl revert "$IFACE" 2>/dev/null || true
fi

restore_backups
systemctl daemon-reload

if systemctl is-active --quiet systemd-resolved; then
  systemctl restart systemd-resolved 2>/dev/null || true
  sleep 1
  if command -v resolvectl >/dev/null 2>&1; then
    resolvectl flush-caches 2>/dev/null || true
  fi
fi

log "已停止并移除 course-dns-probe 定时器与服务，已还原链路 DNS 与 drop-in 配置。"
log "保留 /var/log/course-dns.log、journal、syslog 及 Loki 中的历史记录。"
if [ -n "$IFACE" ] && command -v resolvectl >/dev/null 2>&1; then
  log "当前接口 $IFACE 的解析器状态："
  resolvectl status "$IFACE" || true
fi
