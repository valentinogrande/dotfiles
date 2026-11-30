#!/usr/bin/env bash
# Instala el modo server. Correr con: sudo bash ~/dotfiles/system/server-mode.sh
# Es seguro correrlo más de una vez.
set -euo pipefail
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
step() { echo -e "\033[0;32m[+]\033[0m $1"; }

step "server.target en /etc/systemd/system"
install -Dm644 "$D/server.target" /etc/systemd/system/server.target
systemctl daemon-reload

step "Comando 'modo' en /usr/local/bin"
install -Dm755 "$D/modo" /usr/local/bin/modo

if [[ -f /boot/grub/grub.cfg ]]; then
  step "Entrada 'Arch Linux (server)' en GRUB"
  # Copia la entrada principal de Arch y le agrega systemd.unit=server.target
  entry=$(awk '/^menuentry .Arch Linux. /{p=1} p{print} p&&/^}/{exit}' /boot/grub/grub.cfg)
  if [[ -z $entry ]]; then
    echo "No encontré la entrada 'Arch Linux' en grub.cfg, salteo GRUB" >&2
  else
    {
      printf '#!/bin/sh\nexec tail -n +3 $0\n'
      sed -e "s/^menuentry 'Arch Linux'/menuentry 'Arch Linux (server)'/" \
          -e "s/\$menuentry_id_option '[^']*'/\$menuentry_id_option 'arch-server'/" \
          -e '/^\s*linux\s/ s/$/ systemd.unit=server.target/' <<<"$entry"
    } > /etc/grub.d/41_server
    chmod 755 /etc/grub.d/41_server
    grub-mkconfig -o /boot/grub/grub.cfg
  fi
fi

step "Listo. Por defecto sigue arrancando en escritorio; elegí 'Arch Linux (server)' en GRUB o usá 'modo server'."
