# windows - me

\# Diagnostic Transcript — Windows 11 (`CMD`)



| Command | Expected | Got | Concluded |
| :--- | :--- | :--- | :--- |
| `netsh interface show interface` | Ethernet adapter Enabled and Connected | Admin State: Enabled ; State: Connected ; Type: Dedicated ; Interface Name: Ethernet| Layer 1 is fine; the network adapter is up |
| `ipconfig /all` | Valid IPv4 address, DHCP Enabled, IPv4 gateway | DHCP Enabled: No, Autoconfiguration IPv4 169.254.153.105 (APIPA), no IPv4 Default Gateway (only IPv6 fe80::2%6) | DHCP is disabled on Ethernet, so the machine has no valid IPv4 address or IPv4 gateway|
| `ping <gateway>` | Reply from gateway |Reply from fe80::2%6: time<1ms (0% loss) | time<1ms (0% loss)	IPv6 link-local gateway responds, confirming the virtual cable works, but IPv4 connectivity is still missing |
| `route print` | Default IPv4 route (0.0.0.0) pointing to the NAT gateway. |No 0.0.0.0 IPv4 default route; interface uses APIPA (169.254.153.105). IPv6 default route (::/0 via fe80::2) is present. | Confirmed missing IPv4 gateway and broken IPv4 addressing; L2 link and VirtualBox NAT router are healthy (proven by IPv6). |
| `ping 8.8.8.8` | | Pinging 8.8.8.8 with 32 bytes of data: PING: transmit failed. General failure. PING: transmit failed. General failure. PING: transmit failed. General failure. PING: transmit failed. General failure. Ping statistics for 8.8.8.8: Packets: Sent = 4, Received = 0, Lost = 4 (100% loss), | error |
| `nslookup google.com` | <resolved IP address> | <actual output> | <layer 6 result> |
| `type C:\\Windows\\System32\\drivers\\etc\\hosts` | <no bad overrides> | <actual output> | <layer 7 result> |
| `<temporary test command>` | <failing test now passes> | <actual output> | <confirmed root cause> |
| `<permanent fix command>` | <setting saved persistently> | <actual output> | <fix applied> |
| `<post-reboot verification>` | <all checks pass after reboot> | <actual output; see `evidence/windows-after-reboot.txt`> | <resolved permanently> |



