# Tau Coffee - standard IT environment (team tau-lab)

> **This is a SAMPLE (Variant 0) to show format and level. It is intentionally smaller than your project. Copying it scores 0.**

IFT 103 Operating System Architecture - capstone, Innotech University, Almaty.
Team **tau-lab**: Aruzhan B., Timur K., Dana S.

## What this is

Tau Coffee is a 10-person coffee roastery in Almaty: the owner, 2 office/accounting
staff and 1 designer on Windows laptops, about 6 roastery staff who share one floor PC,
and one Linux server for the file share and logs. Until now "whoever is free" set up
each laptop. This repository is their standard environment, built as a virtual lab:

| Node | OS | Role | IP |
|------|----|------|----|
| `srv-tau01` | Ubuntu Server 24.04 LTS | Samba file share, nightly backup, logs | 10.20.0.10 (static) |
| `WIN-OFFICE01` | Windows 11 Enterprise (evaluation) | office PC; also plays the floor PC in the lab | 10.20.0.21 (static) |

Network: VirtualBox NAT Network `tau-net`, 10.20.0.0/24. Why this and not host-only or
bridged: [docs/decisions.md](docs/decisions.md#decision-1-lab-network-type).

```
README.md                 this file
BUILD-LOG.md              who did what, weeks 10-16
docs/                     architecture, hardware standard, decisions
scripts/powershell/       New-TauUser.ps1, Get-TauInventory.ps1
scripts/bash/             new-tau-user.sh, backup-share.sh
runbooks/                 the three most likely failures
evidence/                 deployment walkthrough, screenshot list
```

## Deploy in 5 steps

Full commands and a check for every step: [evidence/deployment-walkthrough.md](evidence/deployment-walkthrough.md).

1. **Network** - create the NAT Network: `VBoxManage natnetwork add --netname tau-net --network 10.20.0.0/24 --enable --dhcp off`
2. **Server** - install Ubuntu Server 24.04 as `srv-tau01`, IP 10.20.0.10, add a second disk for `/srv/backup`, install Samba, create `/srv/share`.
3. **Windows** - install Windows 11 as `WIN-OFFICE01`, IP 10.20.0.21, add `10.20.0.10 srv-tau01` to the hosts file, check `Test-NetConnection srv-tau01 -Port 445`.
4. **Scripts** - onboard a user on both sides (`new-tau-user.sh`, `New-TauUser.ps1`), run `Get-TauInventory.ps1`, install `backup-share.sh` with its systemd timer.
5. **Floor baseline** - create the shared `floor` account, map `S:`, take snapshot `floor-baseline`. Then run each runbook once as a test.

## Automation and why each shell

| Task | Script | Shell | Why this shell |
|------|--------|-------|----------------|
| Onboarding (Windows) | `scripts/powershell/New-TauUser.ps1` | PowerShell 5.1 | Local users, groups and NTFS rights are Windows objects; built-in cmdlets and `-WhatIf` |
| Inventory | `scripts/powershell/Get-TauInventory.ps1` | PowerShell 5.1 | `Get-CimInstance` gives typed objects, `Export-Csv` writes them, no text parsing |
| Onboarding (server) | `scripts/bash/new-tau-user.sh` | bash | Native `useradd`/`groupadd` on Ubuntu, nothing extra to install on the server |
| Nightly backup (scheduled) | `scripts/bash/backup-share.sh` | bash | `tar`, `find`, `df`, `flock` do the work; runs from a systemd timer |

Schedule for the backup (full unit files are in the script header):

```
# systemd timer (used):  OnCalendar=*-*-* 02:30:00   Persistent=true
sudo systemctl enable --now tau-backup.timer
# cron alternative, /etc/cron.d/tau-backup:
30 2 * * * root /usr/local/sbin/backup-share.sh
```

All scripts are idempotent (safe to run twice) and log to a file:
`C:\TauData\Logs\onboarding.log`, `/var/log/tau-onboarding.log`, `/var/log/tau-backup.log`.

## Who did what

| Member | Main responsibility | Also did | Hours |
|--------|--------------------|----------|-------|
| Aruzhan B. | Linux server, Samba, `backup-share.sh`, runbook 03 | reviewed all PowerShell, hardware prices (server) | 27 |
| Timur K. | Windows node, both PowerShell scripts, runbook 01 | network design, decision 1 | 26 |
| Dana S. | Architecture, hardware standard, `new-tau-user.sh`, runbook 02 | deployment walkthrough, tested all runbooks as an outsider | 27 |

Week-by-week: [BUILD-LOG.md](BUILD-LOG.md).

## AI-use declaration

| File | Tool | Used for | What we did with it |
|------|------|----------|---------------------|
| `scripts/powershell/Get-TauInventory.ps1` | ChatGPT | Asked which CIM class holds the BIOS serial number | Wrote the script ourselves, tested on WIN-OFFICE01 |
| `scripts/powershell/New-TauUser.ps1` | ChatGPT | Explanation of `SupportsShouldProcess` | Added it ourselves; tested `-WhatIf` and a second run |
| `scripts/bash/backup-share.sh` | GitHub Copilot | Autocomplete suggested `find -mtime +7 -delete` for rotation | Rejected: it can delete every backup after a week of failures. Rewrote as "keep newest 7" |
| `runbooks/02-share-unreachable.md` | ChatGPT | Grammar and wording check | Content and commands are ours, all run in the lab |
| All other files | none | - | - |

## Known limits (honest list)

- Only one Windows VM; it plays both the office PC and the floor PC (snapshot `floor-baseline`).
- No internal DNS: a hosts-file entry is used. In the real office the router would hold it.
- Log collection is basic: Windows scripts write logs to the share; no syslog agent on Windows yet.
- Prices in the hardware standard of this sample are illustrative.
