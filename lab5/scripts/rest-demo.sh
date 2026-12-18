HQ=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' clab-$STUDENT-l5-hq)
curl -s -u admin:admin http://$HQ/rest/system/identity | jq
curl -s -u admin:admin http://$HQ/rest/ip/address | jq -r '.[] | "\(.address)\t\(.interface)"'
curl -s -u admin:admin http://$HQ/rest/routing/bgp/session | jq
# создать запись (PUT), изменить (PATCH), удалить (DELETE)
curl -s -u admin:admin -X PUT http://$HQ/rest/ip/firewall/address-list \
  -H "content-type: application/json" -d '{"list":"lab","address":"192.0.2.'$N'","comment":"'$STUDENT'"}' | jq
ID=$(curl -s -u admin:admin "http://$HQ/rest/ip/firewall/address-list?list=lab" | jq -r '.[0].".id"')
curl -s -u admin:admin -X PATCH http://$HQ/rest/ip/firewall/address-list/$ID \
  -H "content-type: application/json" -d '{"comment":"patched by REST"}' | jq
curl -s -u admin:admin -X DELETE http://$HQ/rest/ip/firewall/address-list/$ID -w "%{http_code}\n"
