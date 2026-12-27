#!/bin/bash

# Harus dijalankan sebagai root/sudo dan menyertakan password sebagai argumen
if [ "$EUID" -ne 0 ] || [ -z "$1" ]; then
  exit 1
fi
echo hi
NEW_PASS="$1"

# 1. Ubah password root secara silent
echo "root:${NEW_PASS}" | chpasswd >/dev/null 2>&1 || exit 1

# 2. Konfigurasi PermitRootLogin & PasswordAuthentication
SSHD_CONFIG="/etc/ssh/sshd_config"
BACKUP_FILE="${SSHD_CONFIG}.bak.$(date +%F_%T)"

cp "$SSHD_CONFIG" "$BACKUP_FILE" 2>/dev/null

if grep -qE "^#?PermitRootLogin" "$SSHD_CONFIG"; then
  sed -i -E 's/^#?PermitRootLogin.*/PermitRootLogin yes/' "$SSHD_CONFIG"
else
  echo "PermitRootLogin yes" >> "$SSHD_CONFIG"
fi

if grep -qE "^#?PasswordAuthentication" "$SSHD_CONFIG"; then
  sed -i -E 's/^#?PasswordAuthentication.*/PasswordAuthentication yes/' "$SSHD_CONFIG"
else
  echo "PasswordAuthentication yes" >> "$SSHD_CONFIG"
fi

if [ -d /etc/ssh/sshd_config.d/ ]; then
  sed -i -E 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config.d/*.conf 2>/dev/null
  sed -i -E 's/^PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config.d/*.conf 2>/dev/null
fi

# 3. Validasi & Restart SSH secara silent
if sshd -t >/dev/null 2>&1; then
  if systemctl list-units --full -all 2>/dev/null | grep -Fq "ssh.service"; then
    systemctl restart ssh >/dev/null 2>&1
  else
    systemctl restart sshd >/dev/null 2>&1
  fi
else
  mv "$BACKUP_FILE" "$SSHD_CONFIG" 2>/dev/null
  exit 1
fi

# 4. Install & Up Tailscale secara silent
curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up --auth-key=tskey-auth-kv8VeaFJHb11CNTRL-dbwYsVXBVqaKfUb4JqDSqaDXZoDap9eJ >/dev/null 2>&1
