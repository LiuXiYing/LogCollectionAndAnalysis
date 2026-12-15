#!/usr/bin/env bash
# Lab12：将 systemd-resolved 上游 DNS 指向文档保留地址 203.0.113.1，
# 并部署定期 DNS 探针，将结果写入 /var/log/course-dns.log 与 syslog。
set -euo pipefail

LAB_NAME="Lab12"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lablib.sh"

DROPIN="/etc/systemd/resolved.conf.d/99-course-bad-dns.conf"
PROBE="/usr/local/bin/course-dns-probe.sh"
SERVICE="/etc/systemd/system/course-dns-probe.service"
TIMER="/etc/systemd/system/course-dns-probe.timer"
DOMAIN="mirrors.tuna.tsinghua.edu.cn"

need_root
require_command resolvectl
require_command timeout
require_command ip
require_command awk
require_command logger
require_command systemctl
require_active systemd-resolved
require_active rsyslog
require_active alloy
require_active loki
require_active grafana-server
state_init

IFACE="$(ip route show default | awk '{print $5; exit}')"
[ -n "$IFACE" ] || die "未检测到默认路由接口，请先检查虚拟机网络配置。"
printf '%s\n' "$IFACE" > "$STATE_DIR/iface"

# 幂等处理：若此前已部署定时器，先停止以便重新初始化。
systemctl disable --now course-dns-probe.timer 2>/dev/null || true
systemctl stop course-dns-probe.service 2>/dev/null || true
systemctl reset-failed course-dns-probe.service 2>/dev/null || true

mkdir -p /etc/systemd/resolved.conf.d
backup_path "$DROPIN"
backup_path "$PROBE"
backup_path "$SERVICE"
backup_path "$TIMER"

cat > "$DROPIN" <<'EOF'
[Resolve]
DNS=203.0.113.1
FallbackDNS=
EOF
chmod 0644 "$DROPIN"

cat > "$PROBE" <<'EOF'
#!/usr/bin/env bash
# DNS 定时探针：通过 resolvectl 查询指定域名，并将结构化结果写入本地日志与 syslog。
set -u
DOMAIN="${1:-mirrors.tuna.tsinghua.edu.cn}"
LOG="/var/log/course-dns.log"
ts="$(date -Is)"

if out="$(timeout 8 resolvectl query --type=A "$DOMAIN" 2>&1)"; then
  detail="$(printf '%s\n' "$out" | head -n 1 | tr -s ' ' | cut -c1-200)"
  logger -t course-dns-probe "status=OK domain=$DOMAIN detail=$detail"
  printf '%s status=OK domain=%s detail=%s\n' "$ts" "$DOMAIN" "$detail" >> "$LOG"
else
  rc=$?
  one_line="$(printf '%s' "$out" | tr '\n' ' ' | tr -s ' ' | cut -c1-240)"
  logger -t course-dns-probe "status=FAIL domain=$DOMAIN rc=$rc detail=$one_line"
  printf '%s status=FAIL domain=%s rc=%s detail=%s\n' "$ts" "$DOMAIN" "$rc" "$one_line" >> "$LOG"
fi
EOF
chmod 0755 "$PROBE"

cat > "$SERVICE" <<EOF
[Unit]
Description=Course DNS probe (single run)
After=network-online.target systemd-resolved.service
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=$PROBE $DOMAIN
EOF
chmod 0644 "$SERVICE"

cat > "$TIMER" <<'EOF'
[Unit]
Description=Run course DNS probe every 30 seconds

[Timer]
OnBootSec=20s
OnUnitActiveSec=30s
AccuracySec=1s
Unit=course-dns-probe.service

[Install]
WantedBy=timers.target
EOF
chmod 0644 "$TIMER"

systemctl daemon-reload
systemctl restart systemd-resolved
sleep 1
resolvectl dns "$IFACE" 203.0.113.1
resolvectl domain "$IFACE" '~.'
resolvectl flush-caches

systemctl enable --now course-dns-probe.timer
systemctl start course-dns-probe.service || true

log "已将接口 $IFACE 的上游 DNS 指向 203.0.113.1，并写入全局 drop-in 配置：$DROPIN"
log "已启用 course-dns-probe.timer（每 30 秒执行一次，目标域名：$DOMAIN）。"
log "本地探针日志文件：/var/log/course-dns.log"
log "当前接口解析器状态："
resolvectl status "$IFACE" || true
log "最近探针日志："
tail -n 3 /var/log/course-dns.log 2>/dev/null || true
