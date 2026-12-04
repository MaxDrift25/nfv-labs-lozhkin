# Запускать: source ~/nfv-labs-lozhkin/set-env.sh
export STUDENT=lozhkin
export N=3
export N AS1=$((65000+N)) AS2=$((65100+N))
export VLAN_A=$((100+N)) VNI_A=$((10100+N)) VLAN_B=$((200+N)) VNI_B=$((10200+N))
printf 'STUDENT=%s N=%s AS1=%s AS2=%s VLAN_A=%s VNI_A=%s VLAN_B=%s VNI_B=%s\n' "$STUDENT" "$N" "$AS1" "$AS2" "$VLAN_A" "$VNI_A" "$VLAN_B" "$VNI_B"
