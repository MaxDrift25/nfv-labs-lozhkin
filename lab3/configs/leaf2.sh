supervisorctl start zebra mgmtd staticd bgpd >/dev/null 2>&1 || true
sudo config interface startup Ethernet4
sudo config interface ip add Ethernet4 10.${N}.0.1/31
sudo config loopback add Loopback0
sudo config interface ip add Loopback0 10.${N}.255.2/32
sudo config vlan add ${VLAN_A}
sudo config interface startup Ethernet0
sudo config vlan member add -u ${VLAN_A} Ethernet0
sudo config vxlan add vtep 10.${N}.255.2
sudo config vxlan evpn_nvo add nvo vtep
sudo config vxlan map add vtep ${VLAN_A} ${VNI_A}
sudo config vlan add ${VLAN_B}
sudo config interface startup Ethernet8
sudo config vlan member add -u ${VLAN_B} Ethernet8
sudo config vxlan map add vtep ${VLAN_B} ${VNI_B}
sudo config save -y
