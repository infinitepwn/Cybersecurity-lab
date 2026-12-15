#!/bin/sh
set -eu
cp /etc/config/firewall /etc/config/firewall.before-experiment2
cp /etc/config/network /etc/config/network.before-experiment2
uci -q delete firewall.dns2_to_lan || true
uci -q delete firewall.@zone[0].network || true
uci add_list firewall.@zone[0].network='lan2'
uci add_list firewall.@zone[0].network='lan3'
uci set firewall.ops=zone
uci set firewall.ops.name='ops'
uci add_list firewall.ops.network='lan1'
uci set firewall.ops.input='ACCEPT'
uci set firewall.ops.output='ACCEPT'
uci set firewall.ops.forward='REJECT'
uci set firewall.ops_to_lan=forwarding
uci set firewall.ops_to_lan.src='ops'
uci set firewall.ops_to_lan.dest='lan'
uci set network.web_direct=route
uci set network.web_direct.interface='wan'
uci set network.web_direct.target='192.168.4.0/24'
uci set network.web_direct.gateway='10.1.1.200'
uci commit firewall
uci commit network
fw4 print >/dev/null
/etc/init.d/network reload
/etc/init.d/firewall reload
printf 'ROUTER1_SETUP_OK\n'