#!/bin/sh
set -eu
umask 077
mkdir -p /root/exp2-backup
iptables-save > /root/exp2-backup/iptables-before.rules
cp -a /etc/fail2ban /root/exp2-backup/fail2ban-before
iptables -N EXP2_SCAN 2>/dev/null || iptables -F EXP2_SCAN
iptables -C INPUT -j EXP2_SCAN 2>/dev/null || iptables -I INPUT 1 -j EXP2_SCAN
iptables -A EXP2_SCAN -i lo -j ACCEPT
iptables -A EXP2_SCAN -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A EXP2_SCAN -p icmp -j ACCEPT
iptables -A EXP2_SCAN -p tcp --dport 22 --syn -j ACCEPT
iptables -A EXP2_SCAN -p tcp --syn -m limit --limit 1/s --limit-burst 3 -j ACCEPT
iptables -A EXP2_SCAN -p tcp --syn -m limit --limit 10/s --limit-burst 20 -j LOG --log-prefix 'SYN scan: '
iptables -A EXP2_SCAN -p tcp --syn -j DROP
iptables -A EXP2_SCAN -p tcp --tcp-flags SYN,ACK,FIN,RST ACK -m limit --limit 10/s --limit-burst 20 -j LOG --log-prefix 'ACK scan: '
iptables -A EXP2_SCAN -p tcp --tcp-flags SYN,ACK,FIN,RST ACK -j DROP
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT
cat > /etc/fail2ban/filter.d/tcp-scan.conf <<'EOF'
[Definition]
failregex = ^.*(?:SYN|ACK) scan:.*SRC=<HOST>.*$
ignoreregex =
EOF
cat > /etc/fail2ban/jail.d/experiment2.local <<'EOF'
[tcp-scan]
enabled = true
filter = tcp-scan
action = iptables-allports[name=TCP-scan, protocol=tcp]
logpath = /var/log/syslog
backend = auto
bantime = 600
findtime = 100
maxretry = 5
EOF
netfilter-persistent save
systemctl enable --now fail2ban
fail2ban-client reload
fail2ban-client status tcp-scan