#!/usr/bin/env bash
# archiso profile definition for IASolgesOS 1.0
iso_name="IASolgesOS"
iso_label="IASOLGES_1_1"
iso_publisher="IASolgesOS <https://github.com/JMBermejias/IASolgesOS>"
iso_application="IASolgesOS Live/Installer"
iso_version="1.1"
install_dir="iasolges"
bootmodes=('bios.syslinux' 'uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:0400"
  ["/etc/gshadow"]="0:0:0400"
  ["/etc/sudoers.d"]="0:0:0750"
  ["/etc/sudoers.d/wheel"]="0:0:0440"
  ["/root/.config"]="0:0:0700"
  ["/etc/skel/.config"]="0:0:0755"
)
bootstrap_tarball_compression=("zstd" "-0" "--auto-threads=physical" "--long")
