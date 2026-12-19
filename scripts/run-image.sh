#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
IMAGE="$ROOT/image/oblique.img"
[ -f "$IMAGE" ] || { echo "Run scripts/build-image.sh first" >&2; exit 1; }
exec qemu-system-aarch64 -machine virt -cpu max -m 2048 -smp 2 \
  -bios "${QEMU_EFI:-/opt/homebrew/share/qemu/edk2-aarch64-code.fd}" \
  -drive if=virtio,format=raw,file="$IMAGE" \
  -device virtio-gpu-pci -display cocoa -serial stdio
