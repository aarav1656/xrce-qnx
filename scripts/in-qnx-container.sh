#!/usr/bin/env bash
# Run a script inside the qnx800 docker image (SDP 8.0 at ~/qnx800) on the build host.
# usage: in-qnx-container.sh <script> [args...]   (script must live under $HOME)
export PATH=/opt/homebrew/bin:$PATH
S=$1; shift
exec docker run --rm --platform linux/amd64 -v "$HOME:$HOME" -e HOME="$HOME" -e QNX_TARGET_ARCH -w "$HOME" qnx800 \
  bash -c '. ~/qnx800/qnxsdp-env.sh >/dev/null; exec bash "$@"' _ "$S" "$@"
