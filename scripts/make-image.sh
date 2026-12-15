#!/usr/bin/env bash
# Build a QNX 8.0 x86_64 QEMU image carrying the Micro XRCE-DDS client examples.
# Run inside the SDP environment (see in-qnx-container.sh). Output: $WORK/output
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=${WORK:-$HOME/xrce-vm}
B=$ROOT/build/qnx-x86_64/examples
AGENT_IP=${AGENT_IP:-10.0.2.2}
AGENT_PORT=${AGENT_PORT:-8888}
mkdir -p "$WORK/local/snippets"
cd "$WORK"
cat > local/snippets/data_files.custom <<EOF
[uid=0 gid=0 perms=0755] /xrce/PublishHelloWorldClient = $B/PublishHelloWorld/PublishHelloWorldClient
[uid=0 gid=0 perms=0755] /xrce/SubscribeHelloWorldClient = $B/SubscribeHelloWorld/SubscribeHelloWorldClient
[uid=0 gid=0 perms=0755] /xrce/PingAgentUDP = $B/PingAgent/UDP/PingAgentUDP
[uid=0 gid=0 perms=0755] /xrce/PublishBigHelloWorldClient = $B/PublishBigHelloWorld/PublishBigHelloWorldClient
[uid=0 gid=0 perms=0755] /xrce/run-publisher.sh = $ROOT/scripts/run-publisher.sh
EOF
cat > local/snippets/post_start.custom <<EOF
export XRCE_AGENT_IP=$AGENT_IP XRCE_AGENT_PORT=$AGENT_PORT
waitfor /data/xrce/run-publisher.sh 60
on -d sh /data/xrce/run-publisher.sh
EOF
mkqnximage --type=qemu --arch=x86_64 --hostname=xrce --ssh-ident=none --clean --build "$@"
echo "image built in $WORK/output"
