#!/bin/sh
# $1 = init file, $2 = seconds the fake config apply lasts, $3 = how to stop
now(){ cut -d" " -f1 /proc/uptime; }
S=/etc/init.d/openwisp-config
$S stop 2>/dev/null; sleep 1
cp /t/$1 $S; chmod +x $S; rm -f /tmp/ev; $S start 2>/dev/null; sleep 2
mkdir -p /tmp/openwisp; touch /tmp/openwisp/applying_conf
(sleep $2; echo "$(now) config applied" >>/tmp/ev; rm -f /tmp/openwisp/applying_conf) &
echo "$(now) stop requested" >>/tmp/ev
case $3 in
 stop) $S stop 2>/dev/null;;
 upgrade) mkdir -p /usr/lib/opkg/info; echo $S >/usr/lib/opkg/info/openwisp-config.list; [ -d /lib/apk/packages ] && echo $S >/lib/apk/packages/openwisp-config.list
  ( export PKG_UPGRADE=1; . /lib/functions.sh; pkgname=openwisp-config default_prerm openwisp-config.prerm ) 2>/dev/null;;
esac
echo "$(now) stop returned" >>/tmp/ev; sleep 2
echo "### $1, apply ${2}s, via $3"; cat /tmp/ev; pgrep -f /usr/sbin/openwisp-config >/dev/null && echo STILL RUNNING; echo; sleep 1
