#!/usr/bin/env bash
set -euo pipefail
echo "Instalando dependencias de construcción..."
sudo pacman -S --needed archiso rsvg-convert imagemagick git
echo "Listo. Ejecuta ./build.sh"
