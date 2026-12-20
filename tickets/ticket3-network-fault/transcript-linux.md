# Linux - Anuar

\# Diagnostic Transcript — Linux (`Bash`)

| Command                   | Expected result              | Actual result                       | Explanation                                                  |
| ------------------------- | ---------------------------- | ----------------------------------- | ------------------------------------------------------------ |
| `ip link`                 | Interface UP                 | `enp0s3` UP, LOWER_UP               | Network interface is enabled and connected                   |
| `ip addr`                 | An address in `10.0.2.x`     | `10.0.2.15/24`                      | Interface is up and DHCP assigned an IP address              |
| `ip route`                | Default route via `10.0.2.2` | Routes via `10.0.2.2`               | VirtualBox NAT gateway is configured                         |
| `ping -c 4 10.0.2.2`      | Reply from gateway           | Reply, 0% packet loss               | Gateway reachable; local network connection works            |
| `ping -c 4 8.8.8.8`       | Reply                        | Reply, 0% packet loss               | Internet connectivity over IPv4 works                        |
| `ping -c 4 google.com`    | Reply                        | 100% packet loss                    | DNS resolves Google to IPv6, but IPv6 routing is unavailable |
| `resolvectl status`       | DNS servers configured       | `8.8.8.8`, `8.8.4.4`                | DNS servers are configured                                   |
| `getent hosts google.com` | Google IP addresses          | IPv6 addresses returned             | DNS resolution works; the problem is IPv6 connectivity       |
| `cat /etc/resolv.conf`    | Valid DNS configuration      | `nameserver 127.0.0.53`             | systemd-resolved local DNS stub is configured                |
| `sudo ufw status`         | Firewall status displayed    | Not checked (command typo: `statu`) | Firewall status still needs verification                     |


