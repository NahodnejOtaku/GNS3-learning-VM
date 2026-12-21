#!/usr/bin/env bash
set -euo pipefail

# Main Debian 13 network interface with access to the network / Internet
WAN_IF="${WAN_IF:-enp1s0}"

if [[ "${EUID}" -ne 0 ]]; then
    echo "Run this script as root (e.g. sudo $0)." >&2
    exit 1
fi

echo "[1/5] Checking and installing packages (dnsmasq, nftables, iproute2)..."
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq dnsmasq nftables iproute2

echo "[2/5] Persistently configuring sysctl parameters (/etc/sysctl.d/99-gns3-isp.conf)..."
cat <<'EOF' > /etc/sysctl.d/99-gns3-isp.conf
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
net.ipv4.conf.all.rp_filter = 2
net.ipv4.conf.default.rp_filter = 2
EOF
sysctl --system >/dev/null

echo "[3/5] Configuring dnsmasq to automatically assign WAN IPv4, IPv6, and gateway settings..."
cat <<EOF > /etc/dnsmasq.d/gns3-isp.conf
bind-dynamic
except-interface=lo
except-interface=${WAN_IF}
interface=gns3-isp1,gns3-isp2,gns3-isp3,gns3-isp4,gns3-isp5,gns3-isp6,gns3-isp7,gns3-isp8,gns3-isp9,gns3-isp10

# IPv4 DHCP ranges (one address for the connected router, plus default gateway and DNS)
dhcp-range=interface:gns3-isp1,10.250.1.2,10.250.1.2,255.255.255.252,1h
dhcp-range=interface:gns3-isp2,10.250.2.2,10.250.2.2,255.255.255.252,1h
dhcp-range=interface:gns3-isp3,10.250.3.2,10.250.3.2,255.255.255.252,1h

dhcp-range=interface:gns3-isp4,203.0.113.10,203.0.113.10,255.255.255.252,1h
dhcp-range=interface:gns3-isp5,203.0.113.14,203.0.113.14,255.255.255.252,1h
dhcp-range=interface:gns3-isp6,203.0.113.18,203.0.113.18,255.255.255.252,1h
dhcp-range=interface:gns3-isp7,203.0.113.22,203.0.113.22,255.255.255.252,1h
dhcp-range=interface:gns3-isp8,203.0.113.26,203.0.113.26,255.255.255.252,1h

dhcp-range=interface:gns3-isp9,100.64.9.2,100.64.9.2,255.255.255.252,1h
dhcp-range=interface:gns3-isp10,100.64.10.2,100.64.10.2,255.255.255.252,1h

# Default DNS servers provided via DHCP
dhcp-option=option:dns-server,1.1.1.1,9.9.9.9

# IPv6 Router Advertisements (default gateway) + deterministic DHCPv6
enable-ra
dhcp-range=interface:gns3-isp1,fd00:250:1::2,fd00:250:1::2,64,1h
dhcp-range=interface:gns3-isp2,fd00:250:2::2,fd00:250:2::2,64,1h
dhcp-range=interface:gns3-isp3,fd00:250:3::2,fd00:250:3::2,64,1h
dhcp-range=interface:gns3-isp4,fd00:250:4::2,fd00:250:4::2,64,1h
dhcp-range=interface:gns3-isp5,fd00:250:5::2,fd00:250:5::2,64,1h
dhcp-range=interface:gns3-isp6,fd00:250:6::2,fd00:250:6::2,64,1h
dhcp-range=interface:gns3-isp7,fd00:250:7::2,fd00:250:7::2,64,1h
dhcp-range=interface:gns3-isp8,fd00:250:8::2,fd00:250:8::2,64,1h
dhcp-range=interface:gns3-isp9,fd00:250:9::2,fd00:250:9::2,64,1h
dhcp-range=interface:gns3-isp10,fd00:250:10::2,fd00:250:10::2,64,1h
EOF

dnsmasq --test

echo "[4/5] nftables rules (only between gns3-isp* and WAN_IF; no changes to other interfaces)..."
mkdir -p /etc/nftables.d
cat <<EOF > /etc/nftables.d/gns3-isp.nft
table inet gns3_isp {
    chain input {
        type filter hook input priority filter; policy accept;

        # DHCP / DHCPv6 / ICMPv6 RA for devices connected to gns3-isp*
        iifname "gns3-isp*" udp dport { 67, 547 } accept
        iifname "gns3-isp*" ip6 nexthdr icmpv6 accept
    }

    chain forward {
        type filter hook forward priority filter; policy accept;

        # Direct routing between all GNS3 ISP interfaces (without NAT)
        iifname "gns3-isp*" oifname "gns3-isp*" accept

        # Outbound and return traffic between GNS3 ISPs and the WAN interface
        iifname "gns3-isp*" oifname "${WAN_IF}" accept
        iifname "${WAN_IF}" oifname "gns3-isp*" ct state established,related accept
    }

    chain postrouting {
        type nat hook postrouting priority srcnat; policy accept;

        # Apply NAT only when traffic leaves a GNS3 ISP through the WAN interface
        iifname "gns3-isp*" oifname "${WAN_IF}" masquerade
    }
}
EOF

if [[ ! -f /etc/nftables.conf ]] || ! grep -q '/etc/nftables.d/\*\.nft' /etc/nftables.conf; then
    cat <<'EOF' > /etc/nftables.conf
#!/usr/sbin/nft -f
flush ruleset
include "/etc/nftables.d/*.nft"
EOF
fi

echo "[5/5] Creating the helper script and systemd service to persist settings across reboots..."
cat <<'EOF' > /usr/local/sbin/gns3-isp-apply.sh
#!/usr/bin/env bash
set -euo pipefail

for i in $(seq 1 10); do
    BR="gns3-isp${i}"
    if ! ip link show "$BR" &>/dev/null; then
        ip link add name "$BR" type bridge
    fi
    ip link set "$BR" up
    ip -6 addr replace "fd00:250:${i}::1/64" dev "$BR"
done

ip addr replace 10.250.1.1/30  dev gns3-isp1
ip addr replace 10.250.2.1/30  dev gns3-isp2
ip addr replace 10.250.3.1/30  dev gns3-isp3

ip addr replace 203.0.113.9/30  dev gns3-isp4
ip addr replace 203.0.113.13/30 dev gns3-isp5
ip addr replace 203.0.113.17/30 dev gns3-isp6
ip addr replace 203.0.113.21/30 dev gns3-isp7
ip addr replace 203.0.113.25/30 dev gns3-isp8

ip addr replace 100.64.9.1/30   dev gns3-isp9
ip addr replace 100.64.10.1/30  dev gns3-isp10

# Static IPv4 routes (connections 1-3)
ip route replace 198.51.100.0/26   via 10.250.1.2 dev gns3-isp1 onlink
ip route replace 198.51.100.64/26  via 10.250.2.2 dev gns3-isp2 onlink
ip route replace 198.51.100.128/26 via 10.250.3.2 dev gns3-isp3 onlink

# Static IPv6 routes (connections 1-8)
ip -6 route replace 2001:db8:1::/48        via fd00:250:1::2 dev gns3-isp1 onlink
ip -6 route replace 2001:db8:2::/48        via fd00:250:2::2 dev gns3-isp2 onlink
ip -6 route replace 2001:db8:3::/48        via fd00:250:3::2 dev gns3-isp3 onlink
ip -6 route replace 2001:db8:100:100::/56  via fd00:250:4::2 dev gns3-isp4 onlink
ip -6 route replace 2001:db8:100:200::/56  via fd00:250:5::2 dev gns3-isp5 onlink
ip -6 route replace 2001:db8:100:300::/56  via fd00:250:6::2 dev gns3-isp6 onlink
ip -6 route replace 2001:db8:200:0:1::/64  via fd00:250:7::2 dev gns3-isp7 onlink
ip -6 route replace 2001:db8:200:0:2::/64  via fd00:250:8::2 dev gns3-isp8 onlink
EOF
chmod +x /usr/local/sbin/gns3-isp-apply.sh

cat <<'EOF' > /etc/systemd/system/gns3-isp.service
[Unit]
Description=GNS3 Simulated ISP Interfaces and Routes
After=local-fs.target
Before=nftables.service dnsmasq.service

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/sbin/gns3-isp-apply.sh

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable gns3-isp.service nftables.service dnsmasq.service
/usr/local/sbin/gns3-isp-apply.sh
nft -f /etc/nftables.conf
systemctl restart dnsmasq.service

echo "Done. Interfaces gns3-isp1..10, routes, nftables, and dnsmasq are active and enabled at boot."
