#!/bin/sh
qemu-system-aarch64 \
  -machine virt,accel=hvf \
  -cpu host \
  -m 4096 \
  -smp 4 \
  -drive if=pflash,format=raw,readonly=on,file=/opt/homebrew/share/qemu/edk2-aarch64-code.fd \
  -drive file=lindisk.img,if=virtio,format=qcow2 \
  -netdev user,id=unet,hostfwd=tcp::9000-:22 \
  -cdrom $1 \
  -boot d \
  -device virtio-net-pci,netdev=unet \
  -device virtio-keyboard-pci \
  -device virtio-serial-pci \
  -device virtserialport,chardev=spicechannel0,name=com.redhat.spice.0 \
  -chardev spicevmc,id=spicechannel0,name=vdagent \
  -device virtio-vga \
  -spice port=5930,addr=127.0.0.1,disable-ticketing=on,gl=off \
  -device usb-tablet
