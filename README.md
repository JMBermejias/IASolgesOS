# IASolgesOS

> Distribución GNU/Linux basada en Arch, orientada a desarrollo, programación e
> inteligencia artificial. Wayland + Hyprland, flujo de trabajo teclado-céntrico,
> live USB, Btrfs con snapshots y menú de recuperación.

- Versión: **1.0**
- Escritorio: **Hyprland** (Wayland)
- Base: **Arch Linux** (`archiso`)
- Sistema de archivos: **Btrfs** con subvolúmenes y snapshots
- Tienda: **Flatpak / Flathub**
- Arranque: **Live ISO** (USB) + instalador asistido

## Descarga

El ISO está disponible en la sección de releases:
<https://github.com/JMBermejias/IASolgesOS/releases/latest>

## Características

- Arranque en vivo para probar antes de instalar.
- Selección de idioma en el arranque (Español / Inglés) y en el instalador.
- Teclado primero: atajos globales, terminal, `ranger`, `neovim`, `pi`, `opencode`.
- IA integrada: `opencode`, `pi` y un asistente local vía Ollama (`iasol-ai`).
- Btrfs con subvolúmenes (`@`, `@home`, `@snapshots`, `@var`) y snapshots
  automáticos antes/después de actualizaciones (`iasol-snap`).
- Menú de recuperación en GRUB (arranque normal, snapshot anterior, rollback,
  shell de rescate, verificación Btrfs).
- Aplicaciones preinstaladas: LibreOffice, Firefox, Thunderbird, Obsidian,
  Kitty, Ranger, Neovim, Thunar, calendario/reloj mundial/tiempo, redes y Bluetooth.

## Estructura

```
IASolgesOS/
├── build.sh                    # construye el ISO (requiere archiso)
├── install-archiso.sh          # instala dependencias de construcción
├── ai/
│   ├── iasol-ai                # asistente IA en terminal
│   └── opencode.json           # configuración de opencode
├── archiso/
│   ├── profiledef.sh
│   ├── packages.both
│   ├── packages.x86_64
│   ├── pacman.conf
│   ├── airootfs/
│   │   ├── etc/
│   │   │   ├── iasolges/version
│   │   │   ├── skel/           # dotfiles del usuario live
│   │   │   ├── sddm.conf.d/
│   │   │   ├── sudoers.d/
│   │   │   ├── xdg/
│   │   │   ├── hostname
│   │   │   ├── locale.gen
│   │   │   ├── locale.conf
│   │   │   ├── vconsole.conf
│   │   │   └── pacman.d/hooks/
│   │   └── root/.config/
│   ├── bootstrap
│   └── mkinitcpio.conf
├── boot/
│   ├── splash.png              # fondo/plymouth de arranque
│   ├── theme/wallpaper.png     # fondo de escritorio
│   └── plymouth/iasolges.plymouth
├── scripts/
│   ├── iasol-install            # instalador asistido en el live
│   ├── iasol-recover           # menú de recuperación
│   ├── iasol-snap              # gestionar snapshots Btrfs
│   ├── iasol-update            # actualización segura
│   ├── iasol-setup             # post-instalación (Flatpak, IA, dotfiles)
│   ├── iasol-firstboot         # primer arranque
│   └── iasol-wifi              # asistente WiFi/Bluetooth
└── .github/workflows/build.yml # construcción en GitHub Actions
```

## Construir el ISO

En Arch Linux (los montajes del chroot requieren root):

```bash
sudo pacman -S archiso librsvg imagemagick
cd ~/Projects/IASolgesOS
sudo ./build.sh
```

También puedes construir sin privilegios en el host usando Podman con un
contenedor privilegiado, o mediante el workflow de GitHub Actions.

El ISO se genera en `out/` y se copia a `~/Projects/IASolgesOS/IASolgesOS-1.0-x86_64.iso`.

Para grabarlo en un pendrive:

```bash
sudo dd if=IASolgesOS-1.0-x86_64.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

> Cambia `/dev/sdX` por tu dispositivo (comprueba con `lsblk`).

## Instalación

Arranca el USB, selecciona **IASolgesOS (Live)** y abre una terminal (`Super + Return`).
Ejecuta:

```bash
iasol-install
```

El asistente permite seleccionar idioma, disco, contraseñas, y crea el layout
Btrfs con subvolúmenes y el menú de recuperación.

## Recuperación

En el arranque aparece el menú **IASolgesOS recovery**:

- Arranque normal
- Arranque con snapshot anterior
- Rollback al último snapshot conocido bueno
- Shell de rescate (root)
- Verificación/reparación Btrfs

Dentro del sistema:

```bash
iasol-snap list
iasol-snap create antes-de-cambios
iasol-update
sudo iasol-recover
```

## IA

- `opencode`: agente de programación en terminal (config en `~/.config/opencode`).
- `pi`: asistente de terminal.
- `iasol-ai pregunta`: usa Ollama local si está disponible; si no, muestra
  instrucciones para instalarlo.

## Licencia

Los scripts propios de IASolgesOS están bajo GPL-3.0. Los paquetes incluidos
mantienen sus propias licencias.
