#!/bin/bash
# Put the normal text console back on tty1. Leaves the packages and font installed.
set -u
[ "$(id -u)" = 0 ] || { echo "Run with sudo."; exit 1; }
rm -f /etc/systemd/system/autovt@tty1.service /etc/systemd/system/getty.target.wants/kmsconvt@tty1.service
systemctl disable kmsconvt@.service >/dev/null 2>&1
systemctl daemon-reload
systemctl stop kmsconvt@tty1.service 2>/dev/null
systemctl enable getty@tty1.service
systemctl restart getty@tty1.service
systemctl is-active getty@tty1.service && echo "Normal console is back on tty1."
