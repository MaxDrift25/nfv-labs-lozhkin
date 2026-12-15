#!/usr/bin/env bash
# Применяет конфигурацию из configs/ ко всем маршрутизаторам лаборатории
set -euo pipefail
: "${STUDENT:?export STUDENT}" "${N:?export N}"
export N AS1=$((65000 + N)) AS2=$((65100 + N))

export VLAN_A=$((100+N)) VNI_A=$((10100+N)) VLAN_B=$((200+N)) VNI_B=$((10200+N))
for r in leaf1 leaf2; do
  c="clab-${STUDENT}-l3-${r}"
  echo "== ${c}: ждём готовности SONiC"
  until docker exec "$c" redis-cli -n 4 exists "PORT|Ethernet0" 2>/dev/null | grep -q 1; do sleep 5; done
  echo "== ${c}: интерфейсы"
  envsubst < "configs/${r}.sh" | docker exec -i "$c" bash
  echo "== ${c}: FRR"
  envsubst < "configs/${r}-frr.conf" | docker exec -i "$c" bash -c 'cat > /tmp/frr.conf && vtysh -f /tmp/frr.conf && vtysh -c "write memory" >/dev/null'
done
docker exec clab-$STUDENT-l3-host3 ip addr add 192.168.$((100+N)).13/24 dev eth1
docker exec clab-$STUDENT-l3-host4 ip addr add 192.168.$((100+N)).14/24 dev eth1
echo "Готово"
