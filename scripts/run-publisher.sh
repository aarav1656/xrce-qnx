#!/bin/sh
# Boot-time payload on the QNX 8.0 guest: report the platform, then run a DDS subscriber and a publisher
# against the Micro XRCE-DDS Agent. Output goes straight to the serial console (line buffered, no pipes).
AGENT_IP=${XRCE_AGENT_IP:-10.0.2.2}
AGENT_PORT=${XRCE_AGENT_PORT:-8888}
exec >/dev/ser1 2>&1
n=0
while [ $n -lt 60 ]; do
  ifconfig -a 2>/dev/null | grep -q "inet 10\." && break
  n=$((n+1)); sleep 1
done
echo "xrce: ===== QNX Micro XRCE-DDS client ====="
uname -a
ifconfig -a | grep -E "^[a-z]+[0-9]*:|inet "
echo "xrce: subscriber + publisher against $AGENT_IP:$AGENT_PORT"
( while true; do /data/xrce/SubscribeHelloWorldClient $AGENT_IP $AGENT_PORT; sleep 2; done ) &
sleep 3
while true; do
  /data/xrce/PublishHelloWorldClient $AGENT_IP $AGENT_PORT 40
  echo "xrce: publisher exited rc=$?, restarting"
  sleep 2
done
