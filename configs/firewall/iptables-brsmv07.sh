#!/usr/bin/env bash
set -euo pipefail

DB_PORT=5432
DB_NET=10.1.2.0/24
MGMT_NET=192.168.1.0/24
SSH_PORT=22

iptables -F INPUT
iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT
iptables -A INPUT -p tcp --dport "$SSH_PORT" -s "$MGMT_NET" -j ACCEPT
iptables -A INPUT -p tcp --dport "$SSH_PORT" -s "$DB_NET" -j ACCEPT
iptables -A INPUT -p tcp --dport "$DB_PORT" -s "$MGMT_NET" -m conntrack --ctstate NEW -j ACCEPT
iptables -A INPUT -p tcp --dport "$DB_PORT" -j LOG --log-prefix "brsmv07-db-deny: " --log-level warning
iptables -A INPUT -p tcp --dport "$DB_PORT" -j DROP
iptables -A INPUT -j DROP
iptables -P INPUT DROP

ip6tables -F INPUT
ip6tables -A INPUT -i lo -j ACCEPT
ip6tables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
ip6tables -A INPUT -p ipv6-icmp -j ACCEPT
ip6tables -A INPUT -p tcp --dport "$DB_PORT" -j DROP
ip6tables -A INPUT -j DROP
ip6tables -P INPUT DROP

install -d /etc/iptables
iptables-save > /etc/iptables/rules.v4
ip6tables-save > /etc/iptables/rules.v6
