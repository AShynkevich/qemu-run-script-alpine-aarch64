#!/bin/sh

qemu-system-aarch64 \
  -machine virt,accel=hvf \
  -cpu host \
  -m 4096 \
  -smp 4 \
  -drive if=pflash,format=raw,readonly=on,file=/opt/homebrew/share/qemu/edk2-aarch64-code.fd \
  -drive file=lindisk.img,if=virtio,format=qcow2 \
  -netdev user,id=unet,hostfwd=tcp::2222-:22 \
  -device virtio-net-pci,netdev=unet \
  -device virtio-gpu-pci \
  -device virtio-serial-pci,id=virtio-serial0,max_ports=2 \
  -chardev qemu-vdagent,id=vdagent,name=vdagent,clipboard=on,mouse=off \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 \
  -usb \
  -device qemu-xhci,id=xhci \
  -device usb-kbd,bus=xhci.0 \
  -device usb-mouse,bus=xhci.0 \
  -device usb-tablet,bus=xhci.0 \
  -display cocoa,show-cursor=on,full-grab=on
