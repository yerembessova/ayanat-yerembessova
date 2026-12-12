# Build log - team tau-lab

Weeks 10-16 (spring 2026). Commit refs are short hashes in our repository; PR = pull request.
Every PR was reviewed by someone who did not write it.

| Week | Dates | Who | What | Commit / PR | Hours |
|------|-------|-----|------|-------------|-------|
| 10 | 30 Mar - 5 Apr | Dana | Interviewed the "client" (role-play), wrote node list and first diagram | `a3f9c21` | 3 |
| 10 | | Timur | Compared NAT Network / host-only / bridged in VirtualBox, wrote decision 1 | `b71e0d4` | 3 |
| 10 | | Aruzhan | Repo skeleton, README draft, created `tau-net` and empty VMs | `c02d88e` PR #1 | 3 |
| 11 | 6 - 12 Apr | Aruzhan | Ubuntu install, static IP (netplan), second disk for `/srv/backup` | `d4410ab` | 4 |
| 11 | | Timur | Windows 11 install, static IP, hosts file, ping and port 445 tests | `e9c3f17` | 4 |
| 11 | | Dana | Hardware standard: roles, prices from Technodom, Sulpak, Alser, Shop.kz | `f15a6b2` PR #2 | 4 |
| 12 | 13 - 19 Apr | Aruzhan | Samba config, share layout, ufw rules | `1b8e4c0` PR #3 | 4 |
| 12 | | Dana | `new-tau-user.sh` first version, shellcheck clean | `2c7d9e1` PR #4 | 4 |
| 12 | | Timur | `New-TauUser.ps1` first version (no `-WhatIf` yet) | `3d0a5f2` | 4 |
| 13 | 20 - 26 Apr | Timur | `-WhatIf`, idempotency, folder ACL; reviewed Dana's bash script | `4e6b1a3` PR #5 | 4 |
| 13 | | Aruzhan | `backup-share.sh` + systemd timer, decision 3; reviewed Timur's PowerShell | `5f2c7b4` PR #6 | 4 |
| 13 | | Dana | Fixed `new-tau-user.sh` second-run bug (group already existed) found by Timur | `6a9d3c5` | 2 |
| 14 | 27 Apr - 3 May | Timur | `Get-TauInventory.ps1`, CSV copied to share | `7b4e8d6` PR #7 | 4 |
| 14 | | Aruzhan | Backup rotation rewritten to "keep newest 7" (see AI table), restore test | `8c1f9e7` | 3 |
| 14 | | Dana | Decision 2: floor PC spare plan, agreed with the owner (role-play) | `9d7a0f8` PR #8 | 4 |
| 15 | 4 - 10 May | Timur | Runbook 01 (floor PC), `floor-baseline` snapshot | `0e3b1a9` PR #9 | 4 |
| 15 | | Dana | Runbook 02 (share unreachable) | `a1c4d2b` | 5 |
| 15 | | Aruzhan | Runbook 03 (disk full), filled the disk on purpose to test it | `b2d5e3c` PR #10 | 4 |
| 16 | 11 - 17 May | Dana | Deployment walkthrough; rebuilt from empty VMs following it, fixed 3 gaps | `c3e6f4d` PR #11 | 5 |
| 16 | | Aruzhan | Screenshots, final README, AI declaration | `d4f7a5e` | 5 |
| 16 | | Timur | Each runbook followed by another member; fixed unclear steps | `e5a8b6f` PR #12 | 3 |

**Totals:** Aruzhan 27 h, Timur 26 h, Dana 27 h.

What went wrong: in week 13 the first `new-tau-user.sh` failed on the second run because
`groupadd` errors when the group exists. Found during review, fixed in `6a9d3c5`.
