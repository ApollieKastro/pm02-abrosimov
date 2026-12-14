/interface vlan add name=vlan101-db vlan-id=101 interface=bridge-trunk comment="Brsmv07 VLAN 101 для сервера БД"
/ip address add address=10.1.2.254/24 interface=vlan101-db comment="Brsmv07 адрес сервера БД"
/ip firewall address-list add list=db-brsmv07-allowed address=192.168.1.0/24 comment="Brsmv07 подсеть администраторов"

/ip firewall filter
add chain=input action=accept protocol=tcp dst-port=22 src-address=192.168.1.0/24 comment="Brsmv07 SSH только из подсети администраторов"
add chain=input action=accept protocol=tcp dst-port=5432 src-address-list=db-brsmv07-allowed comment="Brsmv07 разрешить PostgreSQL из 192.168.1.0/24"
add chain=input action=log protocol=tcp dst-port=5432 log-prefix="brsmv07-db-deny" comment="Brsmv07 фиксировать отказы по порту СУБД"
add chain=input action=drop protocol=tcp dst-port=5432 comment="Brsmv07 запретить остальные подключения к PostgreSQL"
