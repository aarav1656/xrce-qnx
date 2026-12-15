#!/usr/bin/env bash
# Micro XRCE-DDS Agent (micro-ROS agent image) on UDP 8888, verbose.
exec docker run --rm --name xrce-agent -p 8888:8888/udp microros/micro-ros-agent:jazzy udp4 --port 8888 -v6
