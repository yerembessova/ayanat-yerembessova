# System & Network Architecture

## Nodes Overview
1. Linux Node (Management & Log Server): Ubuntu Server 24.04 LTS — 10.0.2.4 (впишите свой IP)
2. Windows Node (Client Workstation): Windows 11 Pro — 10.0.2.5 (впишите свой IP)

## Network Topology
Both virtual machines are connected via a shared VirtualBox NAT Network (10.0.2.0/24).

+-----------------------------------+          +-----------------------------------+

|         Ubuntu Server VM          |          |          Windows 11 VM            |
|        IP: 10.0.2.4/24            |<-------->|        IP: 10.0.2.5/24            |
|  - Central Login Log Collector    |   NAT    |  - Event Log Forwarder            |
|  - Weekly CSV Inventory Cron      | Network  |  - Target for Onboarding Scripts  |
+-----------------------------------+          +-----------------------------------+

## Why This Network Design?
* Direct Node-to-Node Communication: Unlike standard NAT mode (where VMs are isolated with identical IPs), a shared NAT Network assigns unique internal IPs to each node, allowing direct ICMP (ping), SSH, and log forwarding traffic.
* Internet Access: Both nodes retain outbound internet access via the virtual gateway (10.0.2.1) to install packages and updates without exposing internal ports to the host's external Wi-Fi network.
