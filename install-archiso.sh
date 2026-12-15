#!/usr/bin/env bash
set -euo pipefail
echo "Instalando dependencias de construcción..."
sudo pacman -S --needed archiso librsvg imagemagick git
echo "Listo. Ejecuta ./build.sh"
