# Screenshots

Placeholder list in the sample: no image files are included here. A real team puts the
PNG files in this folder with exactly these names, and each one must show the hostname or
prompt so it is clear which machine it comes from.

| File | Shows | Walkthrough step |
|------|-------|------------------|
| `01-network-ping.png` | WIN-OFFICE01: `ping srv-tau01` and `Test-NetConnection srv-tau01 -Port 445` = True | 6 |
| `02-samba-ufw.png` | srv-tau01: `testparm -s` OK, `ss -tlnp` with smbd on 445, `ufw status` | 5 |
| `03-new-tau-user-sh-twice.png` | Two runs of `new-tau-user.sh`, second only "exists" lines | 7 |
| `04-new-tauuser-whatif.png` | `New-TauUser.ps1 -WhatIf` output | 7 |
| `05-new-tauuser-second-run.png` | Second run of `New-TauUser.ps1`, nothing changed | 7 |
| `06-inventory-csv.png` | Inventory table and the CSV opened in Notepad | 8 |
| `07-backup-timer.png` | `systemctl list-timers tau-backup.timer` | 9 |
| `08-backup-log-restore.png` | `tau-backup.log` and the restored files in `/tmp/restore` | 9 |
| `09-floor-snapshot.png` | VirtualBox snapshot list with `floor-baseline` | 10 |
| `10-floor-restored.png` | Floor session after snapshot restore, `S:` connected | 10 |
| `11-runbook02-test.png` | `smbd` stopped on purpose, then fixed following runbook 02 | 11 |
| `12-runbook03-test.png` | `/srv/backup` filled on purpose, `df -h` before and after the fix | 11 |
