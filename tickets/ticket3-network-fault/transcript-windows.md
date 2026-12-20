# Windows - Ayanat

# transcript for windows (CMD)
| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `netsh interface show interface` | Ethernet adapter Enabled and Connected | Admin State: Enabled ; State: Connected ; Type: Dedicated ; Interface Name: Ethernet| Layer 1 is fine; the network adapter is up |
| `ipconfig /all` | Valid IPv4 address, DHCP Enabled, IPv4 gateway | [DHCP Enabled: No, Autoconfiguration IPv4 169.254.153.105 (APIPA), no IPv4 Default Gateway (only IPv6 fe80::2%6)](https://github.com/yerembessova/ayanat-yerembessova/blob/main/tickets/ticket3-network-fault/evidence/win-ipconfig-before.txt) | DHCP is disabled on Ethernet, so the machine has no valid IPv4 address or IPv4 gateway|
| `ping <gateway>` | Reply from gateway |Reply from fe80::2%6: time<1ms (0% loss) | time<1ms (0% loss)	IPv6 link-local gateway responds, confirming the virtual cable works, but IPv4 connectivity is still missing |
| `route print` | Default IPv4 route (0.0.0.0) pointing to the NAT gateway. |[No 0.0.0.0 IPv4 default route; interface uses APIPA (169.254.153.105). IPv6 default route (::/0 via fe80::2) is present.](https://github.com/yerembessova/ayanat-yerembessova/blob/main/tickets/ticket3-network-fault/evidence/win-route-print-before.txt) | Confirmed missing IPv4 gateway and broken IPv4 addressing; L2 link and VirtualBox NAT router are healthy (proven by IPv6). |
| `ping 8.8.8.8` | 4 replies from 8.8.8.8 (0% packet loss) | PING: transmit failed. General failure. (100% loss) | Confirmed IPv4 external routing is completely broken due to the missing default gateway |
| `nslookup google.com` | Resolved IPv4/IPv6 addresses for google.com | DNS request timed out against IPv6 DNS server fd17:625c:f037:2::3 | DNS resolution is failing; IPv6 DNS forwarder is unresponsive and IPv4 DNS is unreachable |
| `type C:\Windows\System32\drivers\etc\hosts` | Clean default file with only comments (`#`) | Only default comment lines; no custom host entries | Dead end: ruled out local hosts file tampering or manual overrides |
| `net use` | List of mapped network drives (or empty list) | `There are no entries in the list.` | No pre-configured network shares exist on this machine. |
| `netsh advfirewall show allprofiles` | Firewall enabled with `AllowOutbound` policy on all profiles | [`State: ON`, `Firewall Policy: BlockInbound,AllowOutbound` across Domain, Private, and Public profiles](https://github.com/yerembessova/ayanat-yerembessova/blob/main/tickets/ticket3-network-fault/evidence/win-netsh-advfirewall-show-allprofiles-before.txt)) | Windows Firewall is active and allows outbound traffic; it is not blocking internet connectivity. |
| `netsh interface ip set address "Ethernet" dhcp` & `netsh interface ip set dns "Ethernet" dhcp` | Persistent DHCP configuration saved for IP and DNS | Commands completed silently with exit code 0; `ipconfig /all` shows `DHCP Enabled: Yes` and DNS `8.8.8.8`, `8.8.4.4` | Permanent fix applied to the Windows registry via `netsh`. |
| `shutdown /r /t 0` followed by `ipconfig /all`, `ping 8.8.8.8`, `nslookup google.com` | All network checks pass after a full reboot | [Valid IP `10.0.2.15`, gateway `10.0.2.2`, `ping 8.8.8.8` 0% loss, `nslookup google.com` resolved](https://github.com/yerembessova/ayanat-yerembessova/blob/main/tickets/ticket3-network-fault/evidence/win-after-reboot.txt) | Issue resolved permanently; settings survived system restart. |



# [Here is a link to the Windows output where I verify each command from step 1](https://github.com/yerembessova/ayanat-yerembessova/blob/main/tickets/ticket3-network-fault/evidence/windows-cmd.txt)
#

