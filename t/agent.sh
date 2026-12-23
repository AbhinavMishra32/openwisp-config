#!/bin/sh
trap 'echo "$(cut -d" " -f1 /proc/uptime) agent got TERM" >>/tmp/ev; exit 0' TERM
echo "$(cut -d" " -f1 /proc/uptime) agent started" >>/tmp/ev
while :; do sleep 1 & wait $!; done
