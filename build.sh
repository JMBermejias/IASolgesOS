#!/usr/bin/env bash
# Construye el ISO live de IASolgesOS 1.0
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="$ROOT/out"
# shellcheck source=/dev/null
source "$ROOT/archiso/profiledef.sh"
ISO="$ROOT/${iso_name}-${iso_version}-x86_64.iso"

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
    sed -e 's|chroot_add_mount udev "$1/dev" -t devtmpfs -o mode=0755,nosuid|chroot_add_mount /dev "$1/dev" --bind|' \
        -e 's|chroot_add_mount devpts "$1/dev/pts" -t devpts -o mode=0620,gid=5,nosuid,noexec|chroot_add_mount /dev/pts "$1/dev/pts" --bind|' \
        -e 's|chroot_add_mount shm "$1/dev/shm" -t tmpfs -o mode=1777,nosuid,nodev|chroot_add_mount /dev/shm "$1/dev/shm" --bind|' \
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
  rsvg-convert -w 2560 -h 1440 "$ROOT/boot/plymouth/boot.svg" -o "$ROOT/boot/plymouth/images/background.png"
fi
if [[ ! -f "$ROOT/boot/plymouth/images/bar_track.png" ]]; then
  magick -size 560x4 xc:none -fill '#22303a' -draw 'roundrectangle 0,0 559,3 2,2' "$ROOT/boot/plymouth/images/bar_track.png"
  magick -size 560x4 xc:none -fill '#9acb6a' -draw 'roundrectangle 0,0 559,3 2,2' "$ROOT/boot/plymouth/images/bar_fill.png"
fi

# Copiar tema y scripts al airootfs
install -Dm644 "$ROOT/boot/plymouth/iasolges.plymouth" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/iasolges.plymouth"
install -Dm644 "$ROOT/boot/plymouth/iasolges.script" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/iasolges.script"
install -Dm644 "$ROOT/boot/plymouth/images/background.png" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/background.png"
install -Dm644 "$ROOT/boot/plymouth/images/bar_track.png" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/bar_track.png"
install -Dm644 "$ROOT/boot/plymouth/images/bar_fill.png" "$ROOT/archiso/airootfs/usr/share/plymouth/themes/iasolges/bar_fill.png"
install -Dm644 "$ROOT/boot/theme/wallpaper.png" "$ROOT/archiso/airootfs/usr/share/iasolges/theme/wallpaper.png"
for f in "$ROOT"/scripts/*; do install -Dm755 "$f" "$ROOT/archiso/airootfs/usr/local/bin/$(basename "$f")"; done
install -Dm755 "$ROOT/ai/iasol-ai" "$ROOT/archiso/airootfs/usr/local/bin/iasol-ai"
mkdir -p "$ROOT/archiso/airootfs/opt/iasol-ai"
install -Dm755 "$ROOT/ai/iasol-ai" "$ROOT/archiso/airootfs/opt/iasol-ai/iasol-ai"
install -Dm644 "$ROOT/ai/opencode.json" "$ROOT/archiso/airootfs/opt/iasol-ai/opencode.json"

rm -rf "$OUT" "$ROOT/.work"
mkarchiso -v -w "$ROOT/.work" -o "$OUT" "$ROOT/archiso"
cp "$OUT"/"${iso_name}-${iso_version}-x86_64.iso" "$ISO"
cp "$OUT"/"${iso_name}-${iso_version}-x86_64.iso.sha512" "$ISO.sha512" 2>/dev/null || sha512sum "$ISO" > "$ISO.sha512"
echo "ISO listo: $ISO"
