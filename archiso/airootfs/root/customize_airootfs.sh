#!/usr/bin/env bash
# Ejecutado por mkarchiso dentro del chroot tras instalar los paquetes.
set -euo pipefail

# --- Locales e idioma ---
sed -i 's/^#\(es_ES.UTF-8\)/\1/; s/^#\(en_US.UTF-8\)/\1/' /etc/locale.gen
locale-gen
echo 'LANG=es_ES.UTF-8' > /etc/locale.conf
echo 'KEYMAP=es' > /etc/vconsole.conf
echo 'iasolgesos' > /etc/hostname
cat > /etc/hosts <<'EOF'
127.0.0.1 localhost
::1 localhost
127.0.1.1 iasolgesos.localdomain iasolgesos
EOF
ln -sf /usr/share/zoneinfo/Europe/Madrid /etc/localtime
hwclock --systohc 2>/dev/null || true

# --- Usuario live ---
useradd -m -G wheel,video,audio,input,power,network,storage -s /bin/zsh iasol
echo 'iasol:iasol' | chpasswd
echo 'root:root' | chpasswd
echo '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/wheel
chmod 440 /etc/sudoers.d/wheel

cp -a /etc/skel/. /home/iasol/
mkdir -p /home/iasol/.config/opencode /home/iasol/.local/bin
cp /opt/iasol-ai/opencode.json /home/iasol/.config/opencode/opencode.json 2>/dev/null || true
cp /opt/iasol-ai/iasol-ai /home/iasol/.local/bin/iasol-ai 2>/dev/null || true
cat >> /home/iasol/.zprofile <<'EOF'
# IASolgesOS live: lanzar Hyprland en la tty1
if [[ $(tty) == /dev/tty1 && -z ${WAYLAND_DISPLAY:-} ]]; then
  exec Hyprland
fi
EOF
chown -R iasol:iasol /home/iasol

# --- Servicios ---
systemctl enable NetworkManager bluetooth
systemctl set-default multi-user.target
mkdir -p /etc/systemd/system/getty@tty1.service.d
cat > /etc/systemd/system/getty@tty1.service.d/autologin.conf <<'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin iasol --noclear %I 38400 linux
EOF

# --- Reducir tamaño: documentación, manuales y locales no usados ---
rm -rf /usr/share/doc/* /usr/share/man/* /usr/share/info/* /usr/share/gtk-doc/*
for d in /usr/share/locale/*/; do
  l=$(basename "$d")
  case "$l" in
    es|es_*|en|en_US|en_GB) ;;
    *) rm -rf "$d" ;;
  esac
done

# Solo los pesos de fuente necesarios de JetBrains Mono Nerd Font
for f in /usr/share/fonts/TTF/*.ttf; do
  case "$(basename "$f")" in
    JetBrainsMonoNerdFont-Regular.ttf|JetBrainsMonoNerdFont-Bold.ttf|JetBrainsMonoNerdFont-Italic.ttf|JetBrainsMonoNerdFont-BoldItalic.ttf|JetBrainsMonoNerdFontMono-Regular.ttf|JetBrainsMonoNerdFontMono-Bold.ttf) ;;
    *) rm -f "$f" ;;
  esac
done

# --- Versión ---
mkdir -p /etc/iasolges
echo 'IASolgesOS 1.2' > /etc/iasolges/version

# --- Plymouth ---
mkdir -p /etc/plymouth
printf '[Daemon]\nTheme=iasolges\n' > /etc/plymouth/plymouthd.conf
plymouth-set-default-theme iasolges 2>/dev/null || true

# Regenerar initramfs para que el tema IASolgesOS vaya dentro del arranque temprano
mkinitcpio -P

exit 0
