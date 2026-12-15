#!/usr/bin/env bash
# Boot the QNX 8.0 image under QEMU (user-mode net: guest reaches the host at 10.0.2.2). Serial console on tcp :5570.
cd "${WORK:-$HOME/xrce-vm}"
exec qemu-system-x86_64 -name xrce-vm -smp 2 -cpu max -m 1G \
  -drive file=output/disk-qemu.vmdk,if=ide,id=drv0 -kernel output/ifs.bin \
  -netdev user,id=net0,hostfwd=tcp::7722-:22 -device virtio-net-pci,netdev=net0 \
  -object rng-random,filename=/dev/urandom,id=rng0 -device virtio-rng-pci,rng=rng0 \
  -display none -monitor none -serial tcp:0.0.0.0:5570,server,nowait -pidfile output/qemu.pid
