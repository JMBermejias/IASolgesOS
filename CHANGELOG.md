# Changelog

## [1.2] - 2026-12-18

### Añadido
- Paridad completa con los componentes de la barra de Omarchy: indicadores de
  privacidad (cámara/micrófono/compartir pantalla), micrófono, brillo y agentes
  IA (`opencode`/`pi`).
- Estilo de barra flotante tipo píldora, con workspaces en cápsula.
- Scripts `iasol-brightness` e `iasol-agents`.

### Mejorado
- Splash de Plymouth a alta resolución (2560x1440): nueva composición con anillo
  luminoso, marca y lema, barra de progreso animada y puntos de estado.
- Nuevo diseño del fondo de arranque (`boot/plymouth/boot.svg`).

## [1.1] - 2026-12-15

### Añadido
- Barra superior con waybar replicando los componentes de Omarchy: menú,
  workspaces, reloj con calendario, tiempo, actualizaciones, bandeja,
  teclado, Bluetooth, audio, red, CPU, memoria, batería y energía.
- Menú de todas las aplicaciones instaladas con `Super+M` (wofi drun),
  también accesible desde el botón de la barra.
- Menú de energía con `Super+P` (`iasol-power`).
- Tema visual de wofi coherente con la barra.
- Módulos `iasol-weather` e `iasol-update-check` para la barra.

### Cambiado
- `Super+Shift+W` abre ahora el asistente WiFi/Bluetooth.

## [1.0] - 2026-12-15

### Añadido
- Perfil `archiso` para ISO live x86_64 con BIOS + UEFI.
- Hyprland (Wayland) con atajos de teclado para terminal, menú, archivos, IA,
  snapshots y recuperación.
- Instalador asistido Btrfs (`iasol-install`) con subvolúmenes `@`, `@home`,
  `@var`, `@snapshots`, `@swap`, swapfile y GRUB con menú de recuperación.
- Snapshots automáticos antes/después de actualizaciones (`iasol-snap`, hook
  pacman, `iasol-update`).
- Menú de recuperación (`iasol-recover`): snapshots, rollback, verificación
  Btrfs, reparación GRUB y shell de rescate.
- IA: `opencode`, `pi` y `iasol-ai` (Ollama local).
- Aplicaciones: LibreOffice, Firefox, Thunderbird, Obsidian, Kitty, Ranger,
  Neovim, Thunar, calendario, reloj mundial y tiempo.
- Red y Bluetooth: NetworkManager, iwd, blueman, `iasol-wifi`.
- Tienda Flatpak/Flathub.
- Fondo y splash propios de IASolgesOS.
- Workflow de GitHub Actions para construir el ISO.
