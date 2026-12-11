# Architecture

## Lab diagram

```
            Host laptop (VirtualBox 7 / UTM)
            ssh -p 2210 tauadmin@127.0.0.1 --(port forward)--+
                                                           |
  +------------------- NAT Network "tau-net" 10.20.0.0/24 -|---------------+
  |                                                        v               |
  |   +----------------------+                  +-----------------------+ |
  |   | WIN-OFFICE01         |   SMB tcp/445    | srv-tau01             | |
  |   | Windows 11 Ent. eval |----------------->| Ubuntu Server 24.04   | |
  |   | 10.20.0.21 static    |                  | 10.20.0.10 static     | |
  |   | 2 vCPU, 4 GB, 64 GB  |                  | 2 vCPU, 2 GB          | |
  |   | S: = \\srv-tau01\share                  | sda 25 GB  /          | |
  |   | snapshot floor-baseline                 | sdb 10 GB  /srv/backup| |
  |   +----------------------+                  | smbd, sshd, ufw       | |
  |              |                              | tau-backup.timer 02:30| |
  |              |                              +-----------------------+ |
  |              +----------------+----------------------+                 |
  |                               v                                        |
  |                  gateway / NAT 10.20.0.1  --> Internet (updates)       |
  +------------------------------------------------------------------------+
```

## Addresses and services

| Address | Node | Services, ports | Who may connect |
|---------|------|-----------------|-----------------|
| 10.20.0.1 | VirtualBox NAT gateway | routing to Internet | - |
| 10.20.0.10 | srv-tau01 | SSH 22, SMB 445 | 10.20.0.0/24 only (ufw) |
| 10.20.0.21 | WIN-OFFICE01 | none inbound (Windows Firewall default) | - |
| 10.20.0.22-.49 | reserved for more Windows PCs | | |

DHCP is off in `tau-net`: with five devices, static addresses are simpler to document and
the server address never changes. DNS: 1.1.1.1 and 8.8.8.8; `srv-tau01` is resolved by a
hosts-file entry on Windows.

## Share layout on srv-tau01

| Path | Owner:group | Mode | Who |
|------|-------------|------|-----|
| `/srv/share` | root:tau-staff | 0750 | everyone with an account |
| `/srv/share/office`, `design`, `management`, `floor` | root:tau-<dept> | 2770 | that department (setgid keeps the group on new files) |
| `/srv/share/users/<name>` | <name>:tau-staff | 0700 | only that person |
| `/srv/backup` (second disk) | root:root | 0700 | nobody over the network |

## Reasoning

- **One server, one share.** 10 people do not need a domain controller. Samba with Linux
  groups gives per-department folders; accounts are created by `new-tau-user.sh`.
- **Backup on a separate disk.** If the share disk dies, the backups survive; if the
  backup disk is not mounted, the script stops instead of filling the system disk.
- **Floor PC holds no data.** Roasting logs (Artisan profiles) are saved to `S:\floor`,
  so the floor PC can be swapped or restored without losing anything.
- **Firewall on the server only allows the office subnet.** Port 445 is never exposed.

## Lab vs. real office

| Lab | Real office |
|-----|-------------|
| NAT Network gateway 10.20.0.1 | Office router 10.20.0.1, same subnet plan |
| WIN-OFFICE01 plays office and floor PC | 4 laptops + floor PC + spare, see hardware standard |
| VirtualBox snapshot `floor-baseline` | Pre-imaged spare mini PC on the shelf (decision 2) |
| Second virtual disk | Third physical disk in the server (decision 3) |
