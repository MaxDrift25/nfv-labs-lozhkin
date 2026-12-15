# ЛР3 — VXLAN EVPN

Вариант: **N = 3**. Стенд состоит из leaf1, leaf2 и четырех конечных узлов.

## Схема

![Топология](topology.png)

```mermaid
graph LR
  host1["host1 · 192.168.3.11 · VLAN 103"] --- leaf1["leaf1 · AS 65003 · VTEP 10.3.255.1"]
  host3["host3 · 192.168.103.13 · VLAN 203"] --- leaf1
  leaf1 -- "Ethernet4 · 10.3.0.0/31 · eBGP" --- leaf2["leaf2 · AS 65103 · VTEP 10.3.255.2"]
  leaf1 -. "VXLAN · UDP 4789 · VNI 10103/10203" .- leaf2
  leaf2 --- host2["host2 · 192.168.3.12 · VLAN 103"]
  leaf2 --- host4["host4 · 192.168.103.14 · VLAN 203"]
```

## VLAN и VNI

| VLAN | VNI | Подсеть | Узлы |
|---:|---:|---|---|
| 103 | 10103 | 192.168.3.0/24 | host1, host2 |
| 203 | 10203 | 192.168.103.0/24 | host3, host4 |

## Фактические проверки

- Containerlab: все 6 контейнеров `running`.
- Underlay: BGP-сосед leaf1–leaf2 отображается; ping между loopback `10.3.255.1` и `10.3.255.2` — 3/3.
- EVPN: отображаются маршруты Type-3 и Type-2; удаленный MAC изучен через VTEP `10.3.255.2`.
- VLAN 103: host1 → host2 — 5/5, 0% потерь.
- VLAN 203: host3 → host4 — 3/3, 0% потерь.
- Между VLAN: host1 → host4 — 0/3, 100% потерь.
- Wireshark: внешний UDP destination port 4789, VNI 10103, внутренний ICMP 192.168.3.11 → 192.168.3.12.
- Накладные расходы VXLAN/IPv4/Ethernet: 50 байт без VLAN-тега, FCS и IPv4-опций.

## Примечание

`show vxlan remotevtep` показал `oper_down` для удаленного VTEP 10.3.255.2, несмотря на успешные ping и захват VXLAN-пакета. Причина этого расхождения не установлена. В первичной проверке интерфейсы отображались `down/down`; последующие тесты передачи данных прошли успешно.

## Файлы

- `lab3.clab.yml` — топология Containerlab.
- `configs/`, `apply.sh` — конфигурационные файлы стенда (если присутствуют в комплекте).
- `capture/vxlan-lozhkin.pcap` — захват VXLAN-трафика, если файл сохранен в каталоге `capture`.
- `report_LR3.docx` и `report_LR3.md` — отчет.
- `screenshots/` — восемь скриншотов.
