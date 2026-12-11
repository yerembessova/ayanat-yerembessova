# Runbook 02: File share is unreachable

## Symptom

- Drive `S:` has a red X, or Windows says "Windows cannot access \\\\srv-tau01\\share".
- Files cannot be opened or saved; Artisan on the floor PC cannot save a roast.

## Who notices

Usually the office staff first thing in the morning, or the head roaster. If one person
has the problem, it is probably their PC or password; if everyone does, it is the server.

## Check

Steps 1-2 on the Windows PC (PowerShell), steps 3-7 on the server
(server console, or in the lab from the host: `ssh -p 2210 tauadmin@127.0.0.1`).

1. Can the PC reach the server by name and by address?
   ```powershell
   ping srv-tau01
   ping 10.20.0.10
   ```
   Expected: `Reply from 10.20.0.10: bytes=32 ...`. If only the name fails: hosts-file problem (Fix 1).
2. Is the SMB port open?
   ```powershell
   Test-NetConnection 10.20.0.10 -Port 445
   ```
   Expected: `TcpTestSucceeded : True`.
3. Is Samba running?
   ```bash
   systemctl is-active smbd
   ```
   Expected: `active`.
4. Is it listening on 445?
   ```bash
   sudo ss -tlnp | grep ':445'
   ```
   Expected: a line with `LISTEN` and `users:(("smbd",...`.
5. Does the firewall allow it?
   ```bash
   sudo ufw status | grep -i samba
   ```
   Expected: `Samba                      ALLOW       10.20.0.0/24`.
6. Is the configuration valid?
   ```bash
   testparm -s > /dev/null
   ```
   Expected: the last lines include `Loaded services file OK.`
7. Is the disk full? `df -h /` - expected `Use%` below 90%. If 100%: [runbook 03](03-disk-full-on-server.md).
8. Only one person affected? On the server: `sudo pdbedit -L | grep <username>`
   (expected: `<username>:<uid>:...`). On their PC: `net use` and `cmdkey /list`.

## Fix

| Check that failed | Fix |
|-------------------|-----|
| 1 (name only) | As admin on the PC: `Add-Content C:\Windows\System32\drivers\etc\hosts "10.20.0.10 srv-tau01"` |
| 1-2 (address too) | Server down or cable: check the server is on; in the lab, VM network must be "NAT Network: tau-net". On the server: `ip -4 addr show enp0s3` must show `inet 10.20.0.10/24` |
| 3 or 4 | `sudo systemctl restart smbd`, then `journalctl -u smbd -n 30` to see why it stopped |
| 5 | `sudo ufw allow from 10.20.0.0/24 to any app Samba` |
| 6 | Restore the last good config: `sudo cp /etc/samba/smb.conf.bak-tau /etc/samba/smb.conf && sudo systemctl restart smbd` |
| 8 (no account) | `sudo smbpasswd -a <username>` (new) or `sudo smbpasswd -e <username>` (disabled) |
| 8 (old password cached) | On the PC: `net use S: /delete` and `cmdkey /delete:srv-tau01`, then reconnect (Verify step 1) |

## Verify

1. On the PC: `net use S: \\srv-tau01\share /persistent:yes` - expected `The command completed successfully.`
2. `dir S:\` lists the department folders; create and delete a test file.
3. Ask one other person to open `S:` too.

## Prevent

- Before editing `smb.conf`, always: `sudo cp /etc/samba/smb.conf /etc/samba/smb.conf.bak-tau`, and run `testparm -s` after.
- Use only `new-tau-user.sh` for accounts, so groups and folders are always the same.
- Server is on the UPS; after a power cut check `systemctl is-active smbd`.
