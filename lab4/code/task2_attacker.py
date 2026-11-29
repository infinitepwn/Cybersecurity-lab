#sudo python3 - <<'PY'
from scapy.all import IP, UDP, DNS, DNSQR, DNSRROPT, send

packet = (
    IP(
        src="192.168.3.100",
        dst="192.168.2.10"
    )
    / UDP(
        sport=53000,
        dport=53
    )
    / DNS(
        id=0x1234,
        rd=1,
        qd=DNSQR(
            qname="seclab.online.",
            qtype=255
        ),
        ar=DNSRROPT(rclass=1232)
    )
)

send(packet, count=1, verbose=False)
print("已发送单个 DNS ANY 测试报文")
#PY