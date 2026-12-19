#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT="$ROOT/image"
ROOTFS="$OUT/rootfs"
IMAGE="$OUT/oblique.img"
ARCH=${OBLIQUE_ARCH:-arm64}

command -v debootstrap >/dev/null || { echo "build-image.sh requires a Linux build host with debootstrap" >&2; exit 2; }
command -v qemu-img >/dev/null || { echo "qemu-img is required" >&2; exit 1; }

rm -rf "$ROOTFS"
mkdir -p "$OUT"
sudo debootstrap --arch="$ARCH" --variant=minbase trixie "$ROOTFS" http://deb.debian.org/debian

sudo cp "$ROOT/build/oblique-shell" "$ROOTFS/usr/local/bin/oblique-shell"
sudo chmod +x "$ROOTFS/usr/local/bin/oblique-shell"
sudo mkdir -p "$ROOTFS/etc/wayfire" "$ROOTFS/usr/share/oblique"
sudo cp "$ROOT/packaging/wayfire.ini" "$ROOTFS/etc/wayfire/wayfire.ini"
sudo sh -c 'cat > "$1/etc/systemd/system/oblique-session.service"' sh "$ROOTFS" <<'UNIT'
[Unit]
After=graphical.target
[Service]
User=oblique
Environment=XDG_RUNTIME_DIR=/run/user/1000
ExecStart=/usr/bin/wayfire -c /etc/wayfire/wayfire.ini
Restart=on-failure
[Install]
WantedBy=graphical.target
UNIT
sudo chroot "$ROOTFS" apt-get update
sudo chroot "$ROOTFS" apt-get install -y --no-install-recommends systemd-sysv wayfire swaybg xwayland qt6-wayland qt6-qml qt6-quickcontrols2 x-terminal-emulator xdg-utils dbus-user-session
sudo chroot "$ROOTFS" useradd -m -s /bin/bash oblique || true
sudo chroot "$ROOTFS" systemctl enable oblique-session.service

truncate -s 8G "$IMAGE"
mkfs.ext4 -F "$IMAGE"
mkdir -p "$OUT/mnt"
sudo mount -o loop "$IMAGE" "$OUT/mnt"
sudo cp -a "$ROOTFS/." "$OUT/mnt/"
sudo umount "$OUT/mnt"
echo "Built $IMAGE"
