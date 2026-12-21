[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/D2A32CKYI4)

[English](README.md) | [Čeština](README.cs.md)

# GNS3 learning VM
_VM for learning networks_

## Introduction
This repository contains VM that is designed for teaching and learning networks.

You can setup my already existing image one or build your own.

### Contains of premade image
- The premade image is based on Debian 13 with XFCE desktop.

- It contains GNS3 and VS code.

- Inside GNS3 there are prepared:
  - Mikrotik CHR
  - Custom docker templates for Linux based client PC, server and router.
    - For more about the Docker images see [NahodnejOtaku/GNS3-learning-containers](https://github.com/NahodnejOtaku/GNS3-learning-containers)
  - "Internet" node
    - Using "ISPs" datailed in [Lab ISPs](Lab-ISPs.md)
    
- Home folder cointains the script to set up the "ISPs".
  - [setup-gns3-isp.sh](setup-gns3-isp.sh)

Full software list will be added.

## Setup premade image
There are currently two platforms fully supported: VMM (QEMU/KVM) and VMware. Your expirience with other methods can vary.

### 1. Create VM
This part is different for the two.

#### VMM - QEMU/KVM
1. Download the [qcow2 image file (3.7GB)](https://sspbrno-my.sharepoint.com/:u:/g/personal/filip_cernak_purkynka_cz1/IQBG3_4AJdlwTI0LfFUVLRDAAdi5tWfOo1aPCZfwjH5AY9s?e=d8qbFC).
2. In Virtual Machine Manager click on Create a new virtual machine.
3. Select import existing disk image.
4. Provide the path to the downloaded image and choose Debian 13 as the OS you're installing.
5. Choose RAM size
   - Minimum: 4GB
   - Recommended: at least 8GB
6. Choose the number of CPUs
   - Recommended: at least 4.
   - Can run on less
7. On next page name the VM as you wish and leave the network set to default NAT or change to NAT if not there by default.
   - Because of the policies of the school where I teach it has to be NAT. However, if you're not using it in this school, other options shouldn't do anything bad. Just make sure the VM has connection to the internet if you want to use it to the full potential.
8. Finish and run the VM. Everything should work.

#### VMware (Workstation PRO 17)
1. Download the [vmdk image file (8.5GB)](https://sspbrno-my.sharepoint.com/:u:/g/personal/filip_cernak_purkynka_cz1/IQBTqTpkRYWNTLphIEqrUXhWAUtrVnCh8oV6azIsxFruukw?e=9FWRpq).
2. In VMware click on Create a New Virtual Machine.
3. Choose custom (advanced) configuration.
4. For hardware compatibility you can leave default (something like Workstation 17.5 or later).
5. Next choose "I will install the operating system later."
6. On the next page choose Linux and Debian 13.x 64-bit (or Debian 12.x 64-bit if there isn't option for 13)
7. On the next page choose location and name.
8. On the next page choose number of procesors/procesor cores.
   - Recommended: at least 4.
   - Can run on less
9. On the next page choose the amount of RAM.
   - Minimum: 4GB
   - Recommended: at least 8GB
10. On the next page choose the NAT option.
    - Because of the policies of the school where I teach it has to be NAT. However, if you're not using it in this school, other options shouldn't do anything bad. Just make sure the VM has connection to the internet if you want to use it to the full potential.
11. On the next page leave recommended SCSI Controller. The same for next page, leave the disk type as SCSI.
12. On the next page choose "Use an existing virtual disk" and press next.
13. For existing disk file choose the downloaded image and press next.
14. Finish and run the VM. Everything should work.

### 2. Login
Username: student  
Password: student

This account is in sudoers.

### 3. Setup ISPs
For working ISP simulation you (and Internet node) you have to use the setting script.

> [!NOTE]  
> You have to run this script only the first time or if your VM interface connected to the host changes.

1. Open terminal
   - It should be in home folder (~) by default.
     - If not use: `$ cd ~`
2. Get the name of the link connected to the host.
   - Use: `$ ip link`
     - It should be the one under loopback (lo).
     - Usually enp1s0 or ens33 or eth0.
3. Run `$ sudo WAN_IF=name_of_the_link ./setup-gns3-isp.sh`
   - Example: `$ sudo WAN_IF=enp1s0 ./setup-gns3-isp.sh`

### 4. It's done, you can now use the VM

## Create your own
TODO
