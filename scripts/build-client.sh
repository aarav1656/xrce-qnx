#!/usr/bin/env bash
# Cross-compile Micro XRCE-DDS Client (+ Micro CDR + examples) for QNX 8.0 with qcc.
# Run where the QNX SDP environment is sourced: . ~/qnx800/qnxsdp-env.sh
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
ARCH=${QNX_TARGET_ARCH:-x86_64}
export QNX_TARGET_ARCH=$ARCH
SRC=${CLIENT_SRC:-$ROOT/client}
UPSTREAM_SHA=28a6f2ac4c71ed20323d037239ad5b73bfb10407
if [ ! -d "$SRC" ]; then
  git clone https://github.com/eProsima/Micro-XRCE-DDS-Client.git "$SRC"
  git -C "$SRC" checkout -q $UPSTREAM_SHA
  git -C "$SRC" -c user.name=build -c user.email=build@localhost am "$ROOT"/patches/*.patch
fi
OUT=${OUT:-$ROOT/build/qnx-$ARCH}
: "${QNX_HOST:?source qnxsdp-env.sh first}"
rm -rf "$OUT" && mkdir -p "$OUT"
cmake -S "$SRC" -B "$OUT" \
  -DCMAKE_TOOLCHAIN_FILE="$SRC/toolchains/qnx_toolchain.cmake" -DQNX_TARGET_ARCH="$ARCH" \
  -DCMAKE_BUILD_TYPE=Release -DUCLIENT_PIC=OFF \
  -DUCLIENT_PROFILE_UDP=ON -DUCLIENT_PROFILE_TCP=ON -DUCLIENT_PROFILE_SERIAL=ON \
  -DUCLIENT_BUILD_EXAMPLES=ON
cmake --build "$OUT" -j4
echo "built: $(find "$OUT" -name PublishHelloWorldClient -type f)"
