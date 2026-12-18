export ODL=http://10.104.$N.100:8181
odl_get() { curl -s -u admin:admin "$ODL/rests/data/$1" | jq .; }
put_flow() { # put_flow <номер коммутатора> <id потока> <файл.json>
  curl -s -u admin:admin -X PUT -H "Content-Type: application/json" -d @"$3" \
    -o /dev/null -w "PUT $2: %{http_code}\n" \
    "$ODL/rests/data/opendaylight-inventory:nodes/node=openflow%3A$1/flow-node-inventory:table=0/flow=$2"
}
del_flow() { # del_flow <номер коммутатора> <id потока>
  curl -s -u admin:admin -X DELETE -o /dev/null -w "DELETE $2: %{http_code}\n" \
    "$ODL/rests/data/opendaylight-inventory:nodes/node=openflow%3A$1/flow-node-inventory:table=0/flow=$2"
}
