
# Diagnostic Transcript — Linux (`Bash`)

| Command                   | Expected result              | Actual result                       | Explanation                                                  |
| ------------------------- | ---------------------------- | ----------------------------------- | ------------------------------------------------------------ |
| `ip link`                 | Interface UP                 | `enp0s3` UP, LOWER_UP               | Network interface is enabled and connected                   |
| `ip addr`                 | An address in `10.0.2.x`     | `10.0.2.15/24`                      | Interface is up and DHCP assigned an IP address              |
| `ip route`                | Default route via `10.0.2.2` | [Routes via `10.0.2.2`              | VirtualBox NAT gateway is configured                         |
| `ping -c 4 10.0.2.2`      | Reply from gateway           | Reply, 0% packet loss               | Gateway reachable; local network connection works            |
| `ip neigh` | Gateway MAC address `REACHABLE` | `10.0.2.2 dev enp0s3 lladdr 52:54:00:12:35:00 REACHABLE` | ARP resolution for the gateway works properly. |
| `ip route` | Default route `default via 10.0.2.2 dev enp0s3` | Only specific routes to `8.8.4.4`, `8.8.8.8`, and `10.0.2.0/24`; default route missing (see `evidence/linux-route-before.txt`) | **Fault found on Layer 4:** The IPv4 default route is missing, so general internet traffic has no gateway. |
| `tracepath 8.8.8.8` | Path hops to `8.8.8.8` | Reaches hop 1 (`10.0.2.2`), then `no reply` up to 30 hops | VirtualBox NAT drops traceroute probes beyond the gateway, confirming `8.8.8.8` is specifically routed. |
| `ping -c 4 8.8.8.8` | Replies from `8.8.8.8` | `4 packets transmitted, 4 received, 0% packet loss` | Layer 5 ping to `8.8.8.8` works only because an explicit host route exists for it. |
| `ping -c 4 google.com` | Replies from `google.com` | `Destination unreachable: No route` (100% packet loss over IPv6) | Layer 6/7 external connection fails because IPv4 lacks a default route and falls back to unrouted IPv6. |
| `resolvectl status` | DNS servers configured | `Current DNS Server: 8.8.8.8`, `DNS Servers: 8.8.8.8 8.8.4.4` | Upstream DNS servers are properly configured. |
| `cat /etc/resolv.conf` | Valid DNS stub configuration | `nameserver 127.0.0.53` | Local `systemd-resolved` stub resolver is active. |
| `getent hosts google.com` | Resolved IP addresses for `google.com` | Returned IPv6 addresses (`2a00:1450:4001:c21::71`, etc.) | DNS resolution itself works; failure is purely due to missing IPv4 default routing. |
| `cat /etc/hosts` | No bad host overrides | Standard `127.0.0.1 localhost` and `127.0.1.1 lab01-yerembessova` | Layer 7 local `/etc/hosts` file is clean. |
| `ping -c 4 10.0.2.4` & `smbclient -L //10.0.2.4 -N` | Check peer file server and SMB shares | `Destination Host Unreachable` (100% loss); `Command 'smbclient' not found` | No dedicated SMB file server exists in this subnet; Layer 7 file-share check is N/A. |
| `sudo ufw status` & `ss -tulpn` | Firewall status and listening ports | `Status: inactive`; only local DNS (`53`), DHCP (`68`), and SSH (`22`) listening | Layer 9 firewall is inactive and not blocking outbound traffic. |
| `sudo ip route replace default via 10.0.2.1 dev enp0s3` followed by `ping -c 4 google.com` | Temporary default route restores internet access | `4 packets transmitted, 4 received, 0% packet loss` from `google.com` (`142.251.127.139`) | Confirmed root cause: adding the missing default route immediately restores full internet connectivity. |
| `sudo cat /etc/netplan/*.yaml` & `sudo nano /etc/netplan/00-installer-config.yaml` & `sudo netplan apply` | Remove `use-routes: false` from Netplan config | Removed `dhcp4-overrides: use-routes: false` in `00-installer-config.yaml` and applied Netplan | Permanent fix applied so DHCP automatically installs the default route. |
| `sudo reboot` followed by `ip route` & `ping -c 4 google.com` | Default route and internet persist after reboot | [`default via 10.0.2.1 dev enp0s3` present; `google.com` ping 0% loss (see `evidence/linux-after-reboot.txt`)](https://github.com/yerembessova/ayanat-yerembessova/blob/main/tickets/ticket3-network-fault/evidence/linux-after-reboot.txt) | Issue resolved permanently; settings survived system restart. |

# [Here is a link to the Linux output where I verify each command from step 1](https://github.com/yerembessova/ayanat-yerembessova/blob/main/tickets/ticket3-network-fault/evidence/linux-bash.txt)
