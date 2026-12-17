# Linux

\# Diagnostic Transcript — Ubuntu Server (`bash`)



| Command | Expected | Got | Concluded |

| :--- | :--- | :--- | :--- |

| `ip link` | <adapter UP> | <actual output> | <layer 1 result> |

| `ip addr` | <valid IP and prefix> | <actual output> | <layer 2 result> |

| `ping -c 4 <gateway>` | <replies from gateway> | <actual output> | <layer 3 result> |

| `ip route` | <default route via gateway> | <actual output> | <layer 4 result> |

| `ping -c 4 8.8.8.8` | <replies from 8.8.8.8> | <actual output> | <layer 5 result> |

| `resolvectl status` | <working DNS server> | <actual output; see `evidence/<file>.txt`> | <layer 6 result> |

| `cat /etc/hosts` | <no bad overrides> | <actual output> | <layer 7 result> |

| `<temporary test command>` | <failing test now passes> | <actual output> | <confirmed root cause> |

| `<permanent fix command>` | <setting saved persistently> | <actual output> | <fix applied> |

| `<post-reboot verification>` | <all checks pass after reboot> | <actual output; see `evidence/linux-after-reboot.txt`> | <resolved permanently> |



