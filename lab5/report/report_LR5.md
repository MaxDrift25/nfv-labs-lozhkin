# Лабораторная работа №5
## Виртуализация сетевых функций

**Тема:** Развертывание виртуализированной сети предприятия с использованием BGP, WireGuard и REST API  
**Обучающийся:** Ложкин Максим Васильевич  
**Группа:** К3422  
**Факультет:** Прикладной информатики  
**Дата выполнения:** 18.12.2026

## Введение

Цель лабораторной работы — развернуть виртуализированную сеть предприятия с центральным офисом и филиалом, настроить маршрутизацию между сетевыми узлами, организовать защищенное межофисное соединение и проверить управление маршрутизатором через REST API.

Для достижения цели была подготовлена виртуальная среда на базе WSL Ubuntu 24.04, Docker и Containerlab. В стенде использовались SONiC-VS, MikroTik RouterOS и вспомогательные Linux-узлы. Проверялись адресация, таблицы маршрутизации, BGP-соседство, WireGuard, Firewall/NAT и REST API.

## 1. Развертывание и первичная настройка топологии

### 1.1. Подготовка виртуальной среды и узлов

Проверены Containerlab 0.83.0, архитектура x86_64 и наличие образов `sonic-course:202511`, `vrnetlab/mikrotik_routeros:7.23.8` и `lab-tools:1.0`.

В топологию входят SONiC-коммутатор `dc1`, маршрутизаторы MikroTik `hq` и `br`, а также Linux-узлы `srv1`, `pcb` и `isp`. Параметры стенда задавались переменными `STUDENT=lozhkin` и `N=3`; управляющая сеть Containerlab — `10.105.3.0/24`.

### 1.2. Адресация и маршрутизация

На HQ интерфейс `ether2` получил адрес `10.3.1.2/30`, а `ether3` подключён к внешней сети с адресом `100.64.1.2/30`. На BR интерфейс `ether2` использовался как WAN с адресом `100.64.2.2/30`, а `ether3` обслуживал локальную сеть филиала `10.3.200.0/24`.

Для выхода во внешнюю сеть заданы маршруты через шлюзы `100.64.1.1` и `100.64.2.1`. Доступность соседних внешних шлюзов проверена командой `ping`.

### 1.3. Проверка BGP

Для обмена маршрутами использовались автономные системы AS 65003 и AS 65103. На стороне SONiC настроено BGP-соседство с адресом `10.3.1.2`.

В выводе `show bgp summary` отображается один сосед и один полученный префикс. В итоговой таблице маршрутизации присутствует сеть филиала `10.3.200.0/24` через `10.3.1.2`.

## 2. Связность и защита сетевого взаимодействия

### 2.1. Firewall, NAT и внешний сервис

Для проверки выхода во внешнюю сеть использовался HTTP-сервис на узле `isp`. Тестовый адрес `198.51.100.1` назначен на loopback-интерфейс. Запрос к сервису вернул HTTP 200, а в журнале `isp` появилась запись `GET / HTTP/1.1` со статусом 200.

На HQ проверена статистика правил Firewall. В одном из промежуточных тестов ICMP-запрос из контейнера `isp` к внутреннему адресу `srv1` не получил ответа. Этот результат сохранён как фактический; политика `default deny` отбрасывает трафик, который не соответствует разрешающим правилам.

### 2.2. Межофисный туннель WireGuard

Для защищённого соединения HQ и филиала настроены интерфейсы WireGuard `wg-br` и `wg-hq`. Использовался UDP-порт 13003. Для peer заданы внешние конечные точки `100.64.1.2` и `100.64.2.2`, списки `allowed-address` и `persistent-keepalive=25s`.

Маршрут к сети центрального офиса `10.3.100.0/24` на стороне филиала направлен через WireGuard, а маршрут к сети филиала `10.3.200.0/24` на стороне HQ — через туннель. В выводе интерфейсов видны актуальные сведения о peer и времени последнего handshake. `tcpdump` зафиксировал UDP-пакеты WireGuard на порту 13003.

С узла `pcb` до сервера `srv1` получены ответы на все три ICMP-пакета без потерь.

### 2.3. Итоговая проверка связности

В итоговой проверке BGP-соединение отображается в состоянии `ESTABLISHED`. В таблице маршрутов присутствует сеть филиала `10.3.200.0/24` через `10.3.1.2`. Peer WireGuard использует конечную точку `100.64.2.2` и UDP-порт 13003.

Ping до сервера `10.3.100.10` завершился успешно: получены два ответа из двух. Проверка внешнего HTTP-сервиса вернула код 200. В терминальном снимке также видны первоначальные неудачные попытки SSH-аутентификации; последующее подключение состоялось и итоговые команды выполнились.

## 3. REST API и экспорт конфигурации

### 3.1. Операции GET, PUT, PATCH и DELETE

Через REST API RouterOS GET-запросами получены системная идентичность маршрутизатора, IP-адреса и состояние BGP-сессии.

Методом PUT добавлена тестовая запись address-list `lab` с адресом `192.0.2.3` и комментарием `lozhkin`. Метод PATCH изменил комментарий на `patched by REST`. Завершающий DELETE удалил запись и вернул HTTP-код 204.

### 3.2. Экспорт конфигурации RouterOS

Через endpoint `/rest/export` создан файл `lab5-hq-export`. Затем его содержимое прочитано через `/rest/file/read` блоком размером 32768 байт со смещением 0. Данные сохранены в `configs/hq-export.rsc`.

Размер экспортированного файла составил 2572 байта. В нём присутствуют настройки интерфейсов, WireGuard, BGP, IP-адресации, маршрутов, Firewall и NAT. Стандартные учётные данные на соответствующем снимке замаскированы; приватные ключи в отчёт не включены.

## Заключение

В ходе лабораторной работы развернута виртуальная топология предприятия с центральным офисом и филиалом на базе Containerlab, SONiC-VS, MikroTik RouterOS и Linux-контейнеров. Настроены интерфейсы и IP-адреса, проверены таблицы маршрутизации и BGP-соседство между автономными системами.

Для связи площадок настроен WireGuard. Проверены UDP-обмен, handshake и доступность сервера между офисными подсетями. Дополнительно проверены Firewall, NAT и внешний HTTP-сервис.

В заключительной части выполнены операции GET, PUT, PATCH и DELETE через REST API RouterOS. Тестовая запись создана, изменена и удалена с ответом 204. Конфигурация HQ экспортирована в файл размером 2572 байта. Поставленная цель достигнута: виртуальная сеть настроена, а основные механизмы связности и управления проверены фактическими результатами.

## Приложение А. Основные фрагменты конфигураций

### А.1. SONiC-VS (`configs/dc1.sh`)

```bash
supervisorctl start zebra mgmtd staticd bgpd >/dev/null 2>&1 || true
sudo config interface startup Ethernet0
sudo config interface startup Ethernet4
sudo config interface ip add Ethernet0 10.${N}.100.1/24
sudo config interface ip add Ethernet4 10.${N}.1.1/30
ip route del default dev eth0
```

### А.2. Основные параметры MikroTik HQ

```routeros
/interface wireguard
add listen-port=13003 mtu=1420 name=wg-br

/routing bgp instance
add as=65103 name=hq

/interface wireguard peers
add allowed-address=10.3.254.2/32,10.3.200.0/24 \
    endpoint-address=100.64.2.2 endpoint-port=13003 \
    interface=wg-br name=peer1 persistent-keepalive=25s \
    public-key="[PUBLIC KEY OMITTED]"

/ip address
add address=10.3.1.2/30 comment="to DC" interface=ether2
add address=100.64.1.2/30 comment=WAN interface=ether3
add address=10.3.254.1/32 interface=wg-br

/ip firewall filter
add action=accept chain=input connection-state=established,related
add action=drop chain=input connection-state=invalid
add action=accept chain=input protocol=icmp
add action=accept chain=input dst-port=179 in-interface=ether2 protocol=tcp
add action=accept chain=input dst-port=13003 protocol=udp
add action=drop chain=input in-interface=ether3
add action=accept chain=forward connection-state=established,related
add action=drop chain=forward connection-state=invalid
add action=accept chain=forward in-interface=ether2 out-interface=ether3
add action=accept chain=forward in-interface=wg-br out-interface=ether2
add action=accept chain=forward in-interface=ether2 out-interface=wg-br
add action=drop chain=forward comment="default deny"

/ip firewall nat
add action=masquerade chain=srcnat out-interface=ether3

/ip route
add dst-address=0.0.0.0/0 gateway=100.64.1.1
add dst-address=10.3.200.0/24 gateway=wg-br

/routing bgp connection
add local.role=ebgp name=to-dc remote.address=10.3.1.1 .as=65003

/system identity
set name=hq-lozhkin
```

Публичный ключ WireGuard в текстовом фрагменте опущен; приватный ключ и пароли не включены.
