supervisorctl start zebra mgmtd staticd bgpd >/dev/null 2>&1 || true
sudo config interface startup Ethernet0
sudo config interface startup Ethernet4
sudo config interface ip add Ethernet0 10.${N}.100.1/24
sudo config interface ip add Ethernet4 10.${N}.1.1/30
ip route del default dev eth0
