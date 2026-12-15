set -eu
systemctl stop fail2ban
iptables -F f2b-TCP-scan 2>/dev/null || true
iptables -X f2b-TCP-scan 2>/dev/null || true
sed -i 's/action = iptables\[name=TCP-scan, port=all, protocol=tcp\]/action = iptables-allports[name=TCP-scan, protocol=tcp]/' /etc/fail2ban/jail.d/experiment2.local
systemctl start fail2ban
sleep 5
fail2ban-client set tcp-scan unbanip 192.168.3.20 || true
iptables -S INPUT
fail2ban-client status tcp-scan