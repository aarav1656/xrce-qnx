#!/usr/bin/env bash
# Print toolchain identity and the binary's QNX loader/libs.
B=${1:-$(dirname "$0")/../build/qnx-x86_64/examples/PublishHelloWorld/PublishHelloWorldClient}
qcc -Vgcc_ntox86_64 --version | head -1
file "$B"
ntox86_64-readelf -d "$B" | grep NEEDED
ntox86_64-readelf -p .interp "$B" 2>/dev/null | grep ldqnx
