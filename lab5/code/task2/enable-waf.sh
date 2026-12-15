#!/bin/sh
set -e
cp /etc/modsecurity/modsecurity.conf /etc/modsecurity/modsecurity.conf.before-exp2
sed -i 's/^SecRuleEngine DetectionOnly/SecRuleEngine On/' /etc/modsecurity/modsecurity.conf
apache2ctl configtest
systemctl reload apache2
