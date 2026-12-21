[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/D2A32CKYI4)

[English](README.md) | [Čeština](README.cs.md)

# Výukový virtuální počítač s GNS3
_Virtuální počítač pro výuku počítačových sítí_

## Úvod
Tento repozitář obsahuje virtuální počítač určený k výuce a studiu počítačových sítí.

Můžete použít můj již připravený obraz, nebo si vytvořit vlastní.

### Obsah předpřipraveného obrazu
- Předpřipravený obraz je založený na Debianu 13 s prostředím XFCE.

- Obsahuje GNS3 a VS Code.

- V GNS3 je předpřipravené:
  - MikroTik CHR
  - Vlastní šablony Dockeru pro klientský počítač, server a router založené na Linuxu
    - Více informací o obrazech Dockeru najdete v repozitáři [NahodnejOtaku/GNS3-learning-containers](https://github.com/NahodnejOtaku/GNS3-learning-containers).
  - "Internet"
    - Jedná se o uzel poskytující přístup k simulovaným poskytovatelům internetu.
    - Více v [Poskytovatelé internetu v laboratoři](Lab-ISPs.cs.md).

- V home adresáři se nachází skript pro nastavení fungování virtuálních poskytovatelů internetu.
  - [setup-gns3-isp.sh](setup-gns3-isp.sh)

Úplný seznam softwaru bude doplněn.

## Nastavení předpřipraveného obrazu
V současnosti jsou plně podporovány dvě platformy: VMM (QEMU/KVM) a VMware.  
Jiné způsoby jsou možné, ale nebyly testovány.

### 1. Vytvoření virtuálního počítače
Postup se pro obě platformy liší.

#### VMM – QEMU/KVM
1. Stáhněte [soubor obrazu qcow2 (3,7 GB)](https://sspbrno-my.sharepoint.com/:u:/g/personal/filip_cernak_purkynka_cz1/IQBG3_4AJdlwTI0LfFUVLRDAAdi5tWfOo1aPCZfwjH5AY9s?e=d8qbFC).
2. Ve Správci virtuálních počítačů klikněte na vytvoření nového virtuálního počítače.
3. Vyberte import existujícího obrazu disku.
4. Zadejte cestu ke staženému obrazu a jako instalovaný operační systém zvolte Debian 13.
5. Zvolte velikost operační paměti:
   - Minimum: 4 GB
   - Doporučeno: alespoň 8 GB
6. Zvolte počet procesorů:
   - Doporučeno: alespoň 4.
   - Lze použít i méně.
7. Na další stránce virtuální počítač libovolně pojmenujte a ponechte výchozí síť NAT, případně ji změňte na NAT, pokud není nastavena jako výchozí.
   - Kvůli pravidlům školy, kde učím, musí být nastavena síť NAT. Pokud virtuální počítač nepoužíváte v této škole, jiné možnosti by neměly způsobit problémy. Chcete-li využívat všechny jeho možnosti, ujistěte se, že má připojení k internetu.
8. Dokončete nastavení a spusťte virtuální počítač. Vše by mělo fungovat.

#### VMware (Workstation PRO 17)
1. Stáhněte [soubor obrazu vmdk (8,5 GB)](https://sspbrno-my.sharepoint.com/:u:/g/personal/filip_cernak_purkynka_cz1/IQBTqTpkRYWNTLphIEqrUXhWAUtrVnCh8oV6azIsxFruukw?e=9FWRpq).
2. Ve VMware klikněte na vytvoření nového virtuálního počítače.
3. Zvolte vlastní (pokročilou) konfiguraci.
4. U kompatibility hardwaru můžete ponechat výchozí nastavení (například Workstation 17.5 nebo novější).
5. Poté zvolte „Operační systém nainstaluji později“.
6. Na další stránce zvolte Linux a Debian 13.x 64bitový (nebo Debian 12.x 64bitový, pokud Debian 13 v nabídce není).
7. Na další stránce zvolte umístění a název.
8. Na další stránce zvolte počet procesorů/jader:
   - Doporučeno: alespoň 4.
   - Lze použít i méně.
9. Na další stránce zvolte velikost operační paměti:
   - Minimum: 4 GB
   - Doporučeno: alespoň 8 GB
10. Na další stránce zvolte možnost NAT.
    - Kvůli pravidlům školy, kde učím, musí být nastavena síť NAT. Pokud virtuální počítač nepoužíváte v této škole, jiné možnosti by neměly způsobit problémy. Chcete-li využívat všechny jeho možnosti, ujistěte se, že má připojení k internetu.
11. Na další stránce ponechte doporučený řadič SCSI. Totéž platí pro následující stránku, kde ponechte typ disku SCSI.
12. Na další stránce zvolte „Použít existující virtuální disk“ a klikněte na Další.
13. Jako existující soubor disku vyberte stažený obraz a klikněte na Další.
14. Dokončete nastavení a spusťte virtuální počítač. Vše by mělo fungovat.

### 2. Přihlášení
Uživatelské jméno: student<br>
Heslo: student

Tento účet má oprávnění sudo.

### 3. Nastavení poskytovatelů internetu
Pro správnou simulaci poskytovatelů internetu a uzlu Internet je nutné použít konfigurační skript.

> [!NOTE]
> Skript je potřeba spustit pouze při prvním použití nebo v případě, že se změní síťové rozhraní virtuálního počítače připojené k hostiteli.

1. Otevřete terminál.
   - Ve výchozím nastavení by měl být otevřený v domovské složce (~).
     - Pokud tomu tak není, použijte: `$ cd ~`
2. Zjistěte název rozhraní připojeného k hostiteli.
   - Použijte: `$ ip link`
     - Mělo by jít o rozhraní uvedené pod loopbackem (lo).
     - Obvykle se jmenuje enp1s0, ens33 nebo eth0.
3. Spusťte `$ sudo WAN_IF=nazev_rozhrani ./setup-gns3-isp.sh`.
   - Příklad: `$ sudo WAN_IF=enp1s0 ./setup-gns3-isp.sh`

### 4. Hotovo, virtuální počítač můžete začít používat

## Vytvoření vlastního obrazu
TODO