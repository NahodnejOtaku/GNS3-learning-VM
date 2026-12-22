# Lab ISPs
[English](Lab-ISPs.md) | [Čeština](Lab-ISPs.cs.md)

## What the ISP nodes do
The **Internet** node in GNS3 connects a student's router to one of ten independently simulated Internet service providers (ISPs). Each port represents a different connection with its own addressing and traffic handling. In the lab, the ISPs provide WAN addressing and a default gateway, and, depending on the connection type, route an address block to the student's LAN (public address simulation) or perform network address translation (NAT).

## How to read the table
- **Port / node** identifies which port on the Internet node to connect and the name of the corresponding ISP interface in Debian.
- **IPv4 and IPv6 WAN** describe the connection between the ISP and the student's router WAN interface. For each protocol, the ISP address and prefix length are listed first; this address acts as the default gateway (GW). The student's router address is listed next. The router receives its IPv4 address automatically via DHCPv4 and its IPv6 address via DHCPv6.
- **Routed prefix** lists the address blocks the ISP routes to the student's LAN ("public" IP block), or describes a other type of connection and "public" IP address usage.

## Connection types
- **Ports 1–3: WAN over private IPv4.** The router receives the private WAN address `10.250.x.2` and uses `10.250.x.1` as its gateway. The ISP also routes a separate IPv4 `/26` block and IPv6 `/48` block to the student's LAN. This lets students practise routing their own address blocks behind a router.
- **Ports 4–8: IPv4 directly on the WAN.** The router receives an address from the listed `203.0.113.x/30` network via DHCP. No additional routed IPv4 block for the LAN is listed for this connection type. A separate IPv6 prefix is routed to the LAN: `/56` on ports 4–6 and `/64` on ports 7–8.
- **Ports 9–10: connection behind CGNAT.** The WAN addresses from `100.64.0.0/10` are shared addresses intended for use by network providers; they are not public IPv4 addresses. These connection types do not provide a public address block for the student's LAN.

## Example: port 1
When connected to port 1, the router's WAN interface receives the IPv4 address `10.250.1.2` via DHCPv4 and the IPv6 address `fd00:250:1::2` via DHCPv6. The default gateways are `10.250.1.1` and `fd00:250:1::1`, the ISP interface addresses. The ISP also routes the IPv4 block `198.51.100.0/26` and IPv6 block `2001:db8:1::/48` to the router. To make addresses from these blocks available on the LAN, students must configure the appropriate routing and LAN addressing on their router.

## Notes on the addresses
The public-looking IPv4 and IPv6 prefixes shown here (`198.51.100.0/24`, `203.0.113.0/24`, and `2001:db8::/32`) are reserved for documentation and examples. They are used only for training in this simulation and are not reachable as real public addresses on the Internet. The `fd00::/8` range is intended for local IPv6 networks; in this table, it is used for WAN transport between the ISP and the student's router.

| Port / node | Debian 13 interface | IPv4 WAN (`/30`) + default gateway | IPv6 WAN (`/64`) + default gateway | Routed prefix (to student's LAN) |
| --- | --- | --- | --- | --- |
| **1** | `gns3-isp1` | `10.250.1.1/30` (GW)<br><br>router (DHCPv4): `10.250.1.2` | `fd00:250:1::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:1::2` | IPv4: `198.51.100.0/26`<br><br>IPv6: `2001:db8:1::/48` |
| **2** | `gns3-isp2` | `10.250.2.1/30` (GW)<br><br>router (DHCPv4): `10.250.2.2` | `fd00:250:2::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:2::2` | IPv4: `198.51.100.64/26`<br><br>IPv6: `2001:db8:2::/48` |
| **3** | `gns3-isp3` | `10.250.3.1/30` (GW)<br><br>router (DHCPv4): `10.250.3.2` | `fd00:250:3::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:3::2` | IPv4: `198.51.100.128/26`<br><br>IPv6: `2001:db8:3::/48` |
| **4** | `gns3-isp4` | `203.0.113.9/30` (GW)<br><br>router (DHCPv4): `203.0.113.10` | `fd00:250:4::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:4::2` | IPv4: *directly on WAN*<br><br>IPv6: `2001:db8:100:100::/56` |
| **5** | `gns3-isp5` | `203.0.113.13/30` (GW)<br><br>router (DHCPv4): `203.0.113.14` | `fd00:250:5::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:5::2` | IPv4: *directly on WAN*<br><br>IPv6: `2001:db8:100:200::/56` |
| **6** | `gns3-isp6` | `203.0.113.17/30` (GW)<br><br>router (DHCPv4): `203.0.113.18` | `fd00:250:6::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:6::2` | IPv4: *directly on WAN*<br><br>IPv6: `2001:db8:100:300::/56` |
| **7** | `gns3-isp7` | `203.0.113.21/30` (GW)<br><br>router (DHCPv4): `203.0.113.22` | `fd00:250:7::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:7::2` | IPv4: *directly on WAN*<br><br>IPv6: `2001:db8:200:0:1::/64` |
| **8** | `gns3-isp8` | `203.0.113.25/30` (GW)<br><br>router (DHCPv4): `203.0.113.26` | `fd00:250:8::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:8::2` | IPv4: *directly on WAN*<br><br>IPv6: `2001:db8:200:0:2::/64` |
| **9** | `gns3-isp9` | `100.64.9.1/30` (GW)<br><br>router (DHCPv4): `100.64.9.2` | `fd00:250:9::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:9::2` | *no public block (CGNAT)* |
| **10** | `gns3-isp10` | `100.64.10.1/30` (GW)<br><br>router (DHCPv4): `100.64.10.2` | `fd00:250:10::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:10::2` | *no public block (CGNAT)* |
