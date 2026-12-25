#!/bin/bash
# First login to a new or reset Ubuntu server. Run it through: dots new
# Creates your user and allows your SSH key. Existing users and keys are kept.
set -euo pipefail
name="${1:?usage: dots new NAME [FIRST_USER] [KEY_FILE]}"
first="${2:-ubuntu}"
keyfile="${3:-}"

user="$(ssh -G "$name" | awk '$1=="user"{print $2}')"
ip="$(ssh -G "$name" | awk '$1=="hostname"{print $2}')"
if [ "$ip" = "$name" ]; then
  echo "Add $name to ~/.ssh/config first: chezmoi edit --apply ~/.ssh/config" >&2
  exit 1
fi
pub="$(cut -d' ' -f1,2 ~/.ssh/adx.pub)"

opts=(-t -l "$first")
if [ -n "$keyfile" ]; then
  chmod 600 "$keyfile"
  opts+=(-i "$keyfile")
fi

echo "== Creating $user on $name ($ip), logging in as $first"
# A reset server has a new host key, so forget the old one
ssh-keygen -R "$ip" >/dev/null 2>&1 || true
ssh "${opts[@]}" "$name" "U='$user'; PUB='$pub'; "'
  set -e
  S=sudo
  if [ "$(id -u)" = 0 ]; then S=; fi
  $S apt-get update
  $S apt-get install -y sudo curl rsync
  id "$U" >/dev/null 2>&1 || $S adduser --gecos "" "$U"
  $S usermod -aG sudo "$U"
  G="$(id -gn "$U")"
  D="$(getent passwd "$U" | cut -d: -f6)/.ssh"
  $S install -d -m 700 -o "$U" -g "$G" "$D"
  $S touch "$D/authorized_keys"
  $S grep -qF "$PUB" "$D/authorized_keys" || printf "\n%s\n" "$PUB" | $S tee -a "$D/authorized_keys" >/dev/null
  $S chown "$U:$G" "$D/authorized_keys"
  $S chmod 600 "$D/authorized_keys"
'
