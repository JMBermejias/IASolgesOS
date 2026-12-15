#!/usr/bin/env bash
# Construye el ISO live de IASolgesOS 1.0
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="$ROOT/out"
ISO="$ROOT/IASolgesOS-1.0-x86_64.iso"

echo "== IASolgesOS ISO build =="
command -v mkarchiso >/dev/null || { echo "Falta mkarchiso. Instala: sudo pacman -S archiso"; exit 1; }

# En contenedores, arch-chroot no puede montar devtmpfs dentro del chroot.
# Preparamos una copia parcheada y la anteponemos al PATH (solo durante la build).
IASOL_BIN="$ROOT/.build-bin"
mkdir -p "$IASOL_BIN"
for tool in arch-chroot pacstrap; do
  src=""
  for candidate in "/usr/bin/$tool" "/usr/sbin/$tool" "/bin/$tool"; do
    [[ -f $candidate ]] && { src=$candidate; break; }
  done
  [[ -n $src ]] || continue
  if grep -q 'chroot_add_mount udev' "$src" 2>/dev/null; then
    sed -e 's|chroot_add_mount udev "$1/dev" -t devtmpfs -o mode=0755,nosuid|# IASolgesOS: usar /dev del contenedor \&\&|' \
        -e 's|chroot_add_mount devpts "$1/dev/pts" -t devpts -o mode=0620,gid=5,nosuid,noexec|# IASolgesOS: usar /dev/pts del contenedor \&\&|' \
        -e 's|chroot_add_mount shm "$1/dev/shm" -t tmpfs -o mode=1777,nosuid,nodev|# IASolgesOS: usar /dev/shm del contenedor \&\&|' \
        "$src" > "$IASOL_BIN/$tool"
    if [[ $tool == pacstrap ]]; then
      # Forzar modo no interactivo incluso sin TTY
      sed -i 's|pacman_args+=("$pacmode" "${@:-base}" --config="$tmpfile" --disable-sandbox)|pacman_args+=("$pacmode" "${@:-base}" --config="$tmpfile" --disable-sandbox --noconfirm)|' \
        "$IASOL_BIN/$tool"
    fi
    chmod +x "$IASOL_BIN/$tool"
    echo "[build] $tool parcheado para contenedor"
  fi
done
export PATH="$IASOL_BIN:$PATH"

# Recursos gráficos (si faltan, se generan)
mkdir -p "$ROOT/boot/plymouth/images" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges"
if [[ ! -f "$ROOT/boot/theme/wallpaper.png" ]]; then
  rsvg-convert -w 2560 -h 1440 "$ROOT/boot/theme/wallpaper.svg" -o "$ROOT/boot/theme/wallpaper.png"
fi
if [[ ! -f "$ROOT/boot/plymouth/images/background.png" ]]; then
  magick "$ROOT/boot/theme/wallpaper.png" -resize 1280x720 "$ROOT/boot/plymouth/images/background.png"
fi
if [[ ! -f "$ROOT/boot/plymouth/images/logo.png" ]]; then
  magick -background none -fill '#9acb6a' -font "$(fc-match -f '%{file}' 'DejaVu Sans:style=Bold')" -pointsize 96 label:'IASolgesOS' "$ROOT/boot/plymouth/images/logo.png"
fi

# Copiar tema y scripts al airootfs
install -Dm644 "$ROOT/boot/plymouth/iasolges.plymouth" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/iasolges.plymouth"
install -Dm644 "$ROOT/boot/plymouth/iasolges.script" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/iasolges.script"
install -Dm644 "$ROOT/boot/plymouth/images/background.png" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/background.png"
install -Dm644 "$ROOT/boot/plymouth/images/logo.png" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/logo.png"
install -Dm644 "$ROOT/boot/theme/wallpaper.png" "$ROOT/archiso/airootfs/usr/share/iasolges/theme/wallpaper.png"
for f in "$ROOT"/scripts/*; do install -Dm755 "$f" "$ROOT/archiso/airootfs/usr/local/bin/$(basename "$f")"; done
install -Dm755 "$ROOT/ai/iasol-ai" "$ROOT/archiso/airootfs/usr/local/bin/iasol-ai"
mkdir -p "$ROOT/archiso/airootfs/opt/iasol-ai"
install -Dm755 "$ROOT/ai/iasol-ai" "$ROOT/archiso/airootfs/opt/iasol-ai/iasol-ai"
install -Dm644 "$ROOT/ai/opencode.json" "$ROOT/archiso/airootfs/opt/iasol-ai/opencode.json"
install -Dm644 "$ROOT/archiso/mkinitcpio.conf" "$ROOT/archiso/airootfs/etc/mkinitcpio.conf"

# mkinitcpio / plymouth config
mkdir -p "$ROOT/archiso/airootfs/etc/plymouth"
echo '[Daemon]' > "$ROOT/archiso/airootfs/etc/plymouth/plymouthd.conf"
echo 'Theme=iasolges' >> "$ROOT/archiso/airootfs/etc/plymouth/plymouthd.conf"

rm -rf "$OUT"
# Asegurar directorios de devices en el workdir (necesario si se omite devtmpfs)
mkdir -p "$ROOT/.work/x86_64/airootfs"/{dev/pts,dev/shm,proc,sys,run,tmp}
rm -rf "$OUT"
mkarchiso -v -w "$ROOT/.work" -o "$OUT" "$ROOT/archiso"
cp "$OUT"/IASolgesOS-1.0-x86_64.iso "$ISO"
cp "$OUT"/IASolgesOS-1.0-x86_64.iso.sha512 "$ISO.sha512" 2>/dev/null || sha512sum "$ISO" > "$ISO.sha512"
echo "ISO listo: $ISO"
