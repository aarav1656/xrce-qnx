# Micro XRCE-DDS Client on QNX 8.0

[eProsima Micro XRCE-DDS Client](https://github.com/eProsima/Micro-XRCE-DDS-Client) running natively on QNX 8.0. It is cross-compiled with `qcc` (GCC 12.2) from the QNX SDP 8.0 toolchain, boots inside a QNX 8.0 x86_64 QEMU image, and publishes DDS topics over UDP to a Micro XRCE-DDS Agent running outside the VM. A second client in the same guest subscribes and receives every sample back through the Agent's Fast DDS participant.

The QNX support is a 3-file patch to the upstream client, kept as a single commit on a fork branch so it can go upstream as is:

- Fork branch: <https://github.com/kamalbuilds/Micro-XRCE-DDS-Client/tree/qnx-8-support>
- Patch in this repo: [patches/0001-Add-QNX-8.0-platform-support.patch](patches/0001-Add-QNX-8.0-platform-support.patch)

## What the patch does

| File | Change |
|---|---|
| `CMakeLists.txt` | `CMAKE_SYSTEM_NAME QNX` selects the poll-based POSIX transports (UDP, TCP, serial) and links `libsocket` |
| `src/c/profile/transport/ip/ip_posix.c` | includes `<sys/socket.h>` so `AF_INET` and `inet_pton` resolve on QNX |
| `toolchains/qnx_toolchain.cmake` | new toolchain file for `qcc`, `x86_64` and `aarch64le` |

Every example in the client tree (publisher, subscriber, request/reply, time sync, discovery, ping, best-effort, big topics) links for QNX with this patch.

## Build

Requirements: QNX SDP 8.0 (`qnxsdp-env.sh` sourced), CMake 3.16+, git.

```sh
. ~/qnx800/qnxsdp-env.sh
./scripts/build-client.sh          # clones upstream at the pinned commit, applies the patch, builds for x86_64
QNX_TARGET_ARCH=aarch64le ./scripts/build-client.sh   # 64-bit ARM target
```

Binaries land in `build/qnx-x86_64/examples/*`. Toolchain identity and loader line are recorded in [proof/build.txt](proof/build.txt): `ELF 64-bit LSB pie executable, x86-64, interpreter /usr/lib/ldqnx-64.so.2`, linked against `libsocket.so.4`.

Where the SDP lives in a container, `scripts/in-qnx-container.sh <script>` runs any script inside it with the SDP sourced.

## Run on QNX 8.0 under QEMU

```sh
scripts/in-qnx-container.sh $PWD/scripts/make-image.sh   # mkqnximage: x86_64 QEMU image with the examples in /data/xrce
scripts/run-agent.sh                                     # Micro XRCE-DDS Agent, UDP 8888, verbose
scripts/boot-vm.sh                                       # QEMU user-net, serial console on tcp :5570
nc 127.0.0.1 5570                                        # watch the guest
```

The guest reaches the host at `10.0.2.2`. At boot `/data/xrce/run-publisher.sh` prints `uname -a` and the interface table, starts `SubscribeHelloWorldClient` and runs `PublishHelloWorldClient 10.0.2.2 8888 40` in a loop.

`run-agent.sh` starts the `microros/micro-ros-agent` container. Any Micro XRCE-DDS Agent works: a native build of [Micro-XRCE-DDS-Agent](https://github.com/eProsima/Micro-XRCE-DDS-Agent) listening on `udp4 -p 8888` serves the same session.

## Evidence

All captured from the run in this repository, in [proof/](proof/):

| File | Shows |
|---|---|
| [vm-boot-and-client.log](proof/vm-boot-and-client.log) | serial console from QNX boot to the first publisher and subscriber output |
| [uname.txt](proof/uname.txt) | `QNX xrce 8.0.0 2026/10/30-09:10:05EDT x86pc x86_64` and the guest address `10.0.2.15` |
| [agent-session.log](proof/agent-session.log) | Agent: `create_client`, `session established` from the VM, participant, topic, publisher, datawriter created, then HelloWorld samples written and read through DDS |
| [agent-full.log](proof/agent-full.log) | the complete verbose Agent log of that run, 1463 lines |
| [build.txt](proof/build.txt) | qcc version and the ELF header of the QNX binary |

In the captured run the Agent logged 92 `DataWriter.write` and 81 `DataReader.read` events for the `HelloWorld` topic, each carrying the 25 byte CDR payload of `Hello DDS world!`. The guest console printed `Send topic` and `Received topic` pairs with matching ids.

## Layout

```
patches/     upstream-ready QNX patch
scripts/     build-client.sh, make-image.sh, boot-vm.sh, run-agent.sh, run-publisher.sh (guest payload)
proof/       logs from the QNX 8.0 VM and the Agent
```

## License

Apache-2.0, matching the upstream Micro XRCE-DDS Client. See [LICENSE](LICENSE).
