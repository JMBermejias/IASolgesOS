#!/usr/bin/env bash
# archiso profile definition for IASolgesOS 1.0
iso_name="IASolgesOS"
iso_label="IASOLGES_1_0"
iso_publisher="IASolgesOS <https://github.com/JMBermejias/IASolgesOS>"
iso_application="IASolgesOS Live/Installer"
iso_version="1.0"
install_dir="iasolges"
bootmodes=('bios.syslinux.mbr' 'bios.syslinux.eltorito' 'uefi-x64.systemd-boot.esp' 'uefi-x64.systemd-boot.eltorito')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:0400"
  ["/etc/gshadow"]="0:0:0400"
  ["/etc/sudoers.d"]="0:0:0750"
  ["/etc/sudoers.d/wheel"]="0:0:0440"
  ["/root/.config"]="0:0:0700"
  ["/etc/skel/.config"]="0:0:0755"
)
bootstrap_tarball_compression=("zstd" "-0" "--auto-threads=physical" "--long")
