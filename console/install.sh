#!/bin/bash
# kmscon with a Nerd Font on tty1 only. Usage: install.sh [SIZE]. Undo with undo.sh.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Run with sudo."; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"
FAMILY="JetBrainsMonoNL NFM"
SIZE="${1:-10}"
[[ "$SIZE" =~ ^[0-9]+$ ]] || { echo "Size must be a number."; exit 1; }
CONF=/etc/kmscon/kmscon.conf

# Programs on the tty1 screen, under the normal console or under kmscon.
tree() { local c; for c in $(pgrep -P "$1" || true); do ps -o comm= -p "$c" || true; tree "$c"; done; }
main=$(systemctl show -p MainPID --value kmsconvt@tty1.service)
busy=$({ ps -t tty1 -o comm= || true; if [ "${main:-0}" != 0 ]; then tree "$main"; fi; } | grep -vxE -- '-?(zsh|bash|login|agetty|kmscon)' || true)
if [ -n "$busy" ]; then
  echo "Stopping: something is running on the tty1 screen:"; echo "$busy"; exit 1
fi

trap 'echo "Something failed; restoring the normal console."; bash ./undo.sh; exit 1' ERR

echo "==> Installing kmscon"
dpkg -s kmscon fontconfig >/dev/null 2>&1 || apt-get update
apt-get install -y --no-install-recommends kmscon fontconfig
# The package enables kmscon on every screen; turn that off.
systemctl disable kmsconvt@.service

echo "==> Installing font"
install -d /usr/local/share/fonts/nerd
install -m 644 fonts/*.ttf /usr/local/share/fonts/nerd/
fc-cache -f
fc-match "$FAMILY" | tee /dev/stderr | grep -q 'JetBrainsMonoNLNerdFontMono'

echo "==> Setting font and 30 second screen timeout"
# kmscon ignores the kernel's consoleblank, so it needs its own timeout.
[ -f "$CONF.before-font" ] || cp "$CONF" "$CONF.before-font"
sed -i -E '/^(font-engine|font-name|font-size|dpms-timeout)=/d' "$CONF"
printf 'font-engine=pango\nfont-name=%s\nfont-size=%s\ndpms-timeout=30\n' "$FAMILY" "$SIZE" >> "$CONF"

echo "==> Switching tty1"
ln -sfn /usr/lib/systemd/system/kmsconvt@.service /etc/systemd/system/autovt@tty1.service
mkdir -p /etc/systemd/system/getty.target.wants
ln -sfn /usr/lib/systemd/system/kmsconvt@.service /etc/systemd/system/getty.target.wants/kmsconvt@tty1.service
systemctl disable getty@tty1.service
systemctl daemon-reload
systemctl restart kmsconvt@tty1.service
sleep 5
systemctl is-active kmsconvt@tty1.service
trap - ERR
echo "Done. Look at the $(hostname) screen and log in."
