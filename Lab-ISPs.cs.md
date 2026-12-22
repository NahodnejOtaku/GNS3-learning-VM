# Lab ISPs
[English](Lab-ISPs.md) | [Čeština](Lab-ISPs.cs.md)

## K čemu uzly ISP slouží
Uzel **Internet** v GNS3 připojuje studentský router k jednomu z deseti samostatně simulovaných poskytovatelů internetu (ISP). Každý port představuje jiné připojení s vlastní adresací a způsobem předávání provozu. ISP v laboratorním prostředí zajišťují adresaci WAN, výchozí bránu a podle varianty také směrování adresního rozsahu do studentské LAN (simulace veřejného rozsahu) nebo překlad adres (NAT).

## Jak číst tabulku
- **Port / uzel** určuje, který port uzlu Internetu připojit a jak se jmenuje odpovídající rozhraní ISP v Debianu.
- **IPv4 a IPv6 WAN** popisují spojení mezi ISP a WAN rozhraním studentského routeru. U každého protokolu je nejprve uvedena adresa ISP s délkou prefixu, která slouží jako výchozí brána (GW), a potom adresa studentského routeru. Router získává svou IPv4 adresu automaticky přes DHCPv4 a IPv6 adresu přes DHCPv6.
- **Směrovaný rozsah** uvádí adresy, které ISP předává směrováním do LAN studenta (jeho "veřejný" rozsah), nebo popisuje jinou variantu připojení a veřejné adresy.

## Varianty připojení
- **Porty 1–3: WAN přes privátní IPv4.** Router dostane na WAN privátní adresu `10.250.x.2` a jako bránu použije `10.250.x.1`. ISP navíc směruje do studentské LAN samostatný IPv4 blok `/26` a IPv6 blok `/48`. Student tak může procvičit směrování vlastních adresních rozsahů za routerem.
- **Porty 4–8: IPv4 přímo na WAN.** Router získá přes DHCP adresu z uvedené sítě `203.0.113.x/30`. Tabulka pro tuto variantu neuvádí další směrovaný IPv4 blok do LAN. Pro LAN je uveden samostatný směrovaný IPv6 prefix: `/56` na portech 4–6 a `/64` na portech 7–8.
- **Porty 9–10: připojení za CGNAT.** WAN adresy z rozsahu `100.64.0.0/10` jsou sdílené adresy určené pro provozovatele sítí, ne veřejné IPv4 adresy. Tyto varianty nemají přidělený veřejný rozsah do studentské LAN.

## Příklad: port 1
Po připojení routeru k portu 1 získá jeho WAN rozhraní přes DHCPv4 adresu `10.250.1.2` a přes DHCPv6 adresu `fd00:250:1::2`. Výchozími bránami jsou `10.250.1.1` a `fd00:250:1::1`, tedy adresy rozhraní ISP. ISP zároveň směruje IPv4 blok `198.51.100.0/26` a IPv6 blok `2001:db8:1::/48` směrem k routeru. Aby byly adresy z těchto bloků dostupné v LAN, musí student na svém routeru nastavit odpovídající směrování a adresaci LAN.

## Poznámky k adresám
Uvedené veřejně vypadající IPv4 a IPv6 prefixy (`198.51.100.0/24`, `203.0.113.0/24` a `2001:db8::/32`) jsou vyhrazené pro dokumentaci a příklady. Slouží pouze k výuce v této simulaci a nejsou dosažitelné jako skutečné veřejné adresy na internetu. Rozsah `fd00::/8` je určen pro lokální IPv6 sítě; v tabulce slouží jako WAN transport mezi ISP a studentským routerem.

| Port / uzel | Rozhraní Debian 13 | IPv4 WAN (`/30`) + Default GW | IPv6 WAN (`/64`) + Default GW | Směrovaný rozsah (do LAN studenta) |
| --- | --- | --- | --- | --- |
| **1** | `gns3-isp1` | `10.250.1.1/30` (GW)<br><br>router (DHCPv4): `10.250.1.2` | `fd00:250:1::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:1::2` | IPv4: `198.51.100.0/26`<br><br>IPv6: `2001:db8:1::/48` |
| **2** | `gns3-isp2` | `10.250.2.1/30` (GW)<br><br>router (DHCPv4): `10.250.2.2` | `fd00:250:2::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:2::2` | IPv4: `198.51.100.64/26`<br><br>IPv6: `2001:db8:2::/48` |
| **3** | `gns3-isp3` | `10.250.3.1/30` (GW)<br><br>router (DHCPv4): `10.250.3.2` | `fd00:250:3::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:3::2` | IPv4: `198.51.100.128/26`<br><br>IPv6: `2001:db8:3::/48` |
| **4** | `gns3-isp4` | `203.0.113.9/30` (GW)<br><br>router (DHCPv4): `203.0.113.10` | `fd00:250:4::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:4::2` | IPv4: *přímo na WAN*<br><br>IPv6: `2001:db8:100:100::/56` |
| **5** | `gns3-isp5` | `203.0.113.13/30` (GW)<br><br>router (DHCPv4): `203.0.113.14` | `fd00:250:5::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:5::2` | IPv4: *přímo na WAN*<br><br>IPv6: `2001:db8:100:200::/56` |
| **6** | `gns3-isp6` | `203.0.113.17/30` (GW)<br><br>router (DHCPv4): `203.0.113.18` | `fd00:250:6::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:6::2` | IPv4: *přímo na WAN*<br><br>IPv6: `2001:db8:100:300::/56` |
| **7** | `gns3-isp7` | `203.0.113.21/30` (GW)<br><br>router (DHCPv4): `203.0.113.22` | `fd00:250:7::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:7::2` | IPv4: *přímo na WAN*<br><br>IPv6: `2001:db8:200:0:1::/64` |
| **8** | `gns3-isp8` | `203.0.113.25/30` (GW)<br><br>router (DHCPv4): `203.0.113.26` | `fd00:250:8::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:8::2` | IPv4: *přímo na WAN*<br><br>IPv6: `2001:db8:200:0:2::/64` |
| **9** | `gns3-isp9` | `100.64.9.1/30` (GW)<br><br>router (DHCPv4): `100.64.9.2` | `fd00:250:9::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:9::2` | *žádný veřejný blok (CGNAT)* |
| **10** | `gns3-isp10` | `100.64.10.1/30` (GW)<br><br>router (DHCPv4): `100.64.10.2` | `fd00:250:10::1/64` (GW)<br><br>router (DHCPv6): `fd00:250:10::2` | *žádný veřejný blok (CGNAT)* |
