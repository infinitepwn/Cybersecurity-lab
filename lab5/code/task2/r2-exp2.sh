#!/bin/sh
set -eu
cp /etc/config/firewall /etc/config/firewall.before-experiment2
cp /etc/config/network /etc/config/network.before-experiment2
uci -q delete firewall.dns2_to_lan || true
uci -q delete firewall.web_http || true
uci -q delete firewall.web_https || true
uci set firewall.web_http=redirect
uci set firewall.web_http.name='Exp2-HTTP'
uci set firewall.web_http.src='wan'
uci set firewall.web_http.src_dip='10.1.1.200'
uci set firewall.web_http.src_dport='80'
uci set firewall.web_http.dest='lan'
uci set firewall.web_http.dest_ip='192.168.4.105'
uci set firewall.web_http.dest_port='80'
uci set firewall.web_http.proto='tcp'
uci set firewall.web_http.target='DNAT'
uci set firewall.web_https=redirect
uci set firewall.web_https.name='Exp2-HTTPS'
uci set firewall.web_https.src='wan'
uci set firewall.web_https.src_dip='10.1.1.200'
uci set firewall.web_https.src_dport='443'
uci set firewall.web_https.dest='lan'
uci set firewall.web_https.dest_ip='192.168.4.105'
uci set firewall.web_https.dest_port='443'
uci set firewall.web_https.proto='tcp'
uci set firewall.web_https.target='DNAT'
uci set network.company_users=route
uci set network.company_users.interface='wan'
uci set network.company_users.target='192.168.3.0/24'
uci set network.company_users.gateway='10.1.1.100'
uci set network.company_servers=route
uci set network.company_servers.interface='wan'
uci set network.company_servers.target='192.168.2.0/24'
uci set network.company_servers.gateway='10.1.1.100'
uci commit firewall
uci commit network
fw4 print >/dev/null
/etc/init.d/network reload
/etc/init.d/firewall reload
printf 'ROUTER2_SETUP_OK\n'