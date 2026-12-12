# Deployment walkthrough: from empty laptop to working lab

Tested by Dana S. in week 16 on a laptop that had never run the lab (VirtualBox 7.1,
Windows host). Every step ends with a **Check**; do not continue until it passes.
Screenshot names refer to [screenshots/README.md](screenshots/README.md).

## Network

1. **Create the NAT Network** (host terminal):
   ```
   VBoxManage natnetwork add --netname tau-net --network 10.20.0.0/24 --enable --dhcp off
   VBoxManage natnetwork modify --netname tau-net --port-forward-4 "ssh:tcp:[127.0.0.1]:2210:[10.20.0.10]:22"
   ```
   **Check:** `VBoxManage natnetwork list` shows `Name: tau-net`, `Network: 10.20.0.0/24`,
   `Gateway: 10.20.0.1`, DHCP off.

## Server srv-tau01

2. **Create the VM:** Ubuntu Server 24.04 LTS ISO, 2 vCPU, 2 GB RAM, disk 1 = 25 GB,
   disk 2 = 10 GB, network adapter = NAT Network `tau-net`. In the installer: hostname
   `srv-tau01`, user `tauadmin`, tick "Install OpenSSH server", network IPv4 = Manual:
   subnet `10.20.0.0/24`, address `10.20.0.10`, gateway `10.20.0.1`, DNS `1.1.1.1,8.8.8.8`.
   **Check:** `ip -4 addr show enp0s3` shows `inet 10.20.0.10/24`; `ping -c 2 1.1.1.1` gets replies.
3. **Updates and SSH from the host:** `sudo apt update && sudo apt -y upgrade`.
   **Check:** from the host `ssh -p 2210 tauadmin@127.0.0.1` logs in.
4. **Backup disk:**
   ```bash
   lsblk                                   # the empty 10 GB disk is sdb
   sudo mkfs.ext4 -L tau-backup /dev/sdb
   sudo mkdir -p /srv/backup
   echo 'LABEL=tau-backup /srv/backup ext4 defaults 0 2' | sudo tee -a /etc/fstab
   sudo systemctl daemon-reload && sudo mount -a && sudo chmod 700 /srv/backup
   ```
   **Check:** `findmnt /srv/backup` shows `/dev/sdb ext4`.
5. **Samba and firewall:**
   ```bash
   sudo apt install -y samba
   sudo groupadd -f tau-staff
   sudo install -d -o root -g tau-staff -m 0750 /srv/share
   sudo tee -a /etc/samba/smb.conf > /dev/null <<'EOF'
   [share]
      path = /srv/share
      valid users = @tau-staff
      read only = no
      create mask = 0660
      directory mask = 2770
   EOF
   testparm -s > /dev/null && sudo cp /etc/samba/smb.conf /etc/samba/smb.conf.bak-tau
   sudo systemctl restart smbd
   sudo ufw allow from 10.20.0.0/24 to any port 22 proto tcp
   sudo ufw allow from 10.20.0.0/24 to any app Samba
   sudo ufw enable
   ```
   **Check:** `testparm -s` prints `Loaded services file OK.`; `sudo ss -tlnp | grep :445`
   shows `smbd` listening; `sudo ufw status` shows both rules. (screenshot 02)

## Windows WIN-OFFICE01

6. **Create the VM:** Windows 11 Enterprise Evaluation ISO, 2 vCPU, 4 GB, 64 GB, EFI +
   TPM 2.0 + Secure Boot on, adapter = NAT Network `tau-net`. After setup, PowerShell as admin:
   ```powershell
   Rename-Computer -NewName WIN-OFFICE01 -Restart
   # after the restart:
   New-NetIPAddress -InterfaceAlias Ethernet -IPAddress 10.20.0.21 -PrefixLength 24 -DefaultGateway 10.20.0.1
   Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 1.1.1.1,8.8.8.8
   Add-Content C:\Windows\System32\drivers\etc\hosts "10.20.0.10 srv-tau01"
   ```
   **Check:** `ping srv-tau01` gets `Reply from 10.20.0.10`; `Test-NetConnection srv-tau01 -Port 445`
   shows `TcpTestSucceeded : True`. (screenshot 01). Ping from the server to Windows fails by
   design: Windows Firewall blocks inbound ping.

## Automation

7. **Onboard a test user on both nodes.** Copy the scripts: on the host
   `scp -P 2210 scripts/bash/*.sh tauadmin@127.0.0.1:`; on Windows copy `scripts\powershell`
   to `C:\TauData\Scripts` and run `Unblock-File C:\TauData\Scripts\*.ps1`.
   ```bash
   chmod +x ~/*.sh
   sudo ~/new-tau-user.sh aigerimn office
   sudo smbpasswd -a aigerimn
   sudo ~/new-tau-user.sh aigerimn office      # second run
   ```
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
   cd C:\TauData\Scripts
   .\New-TauUser.ps1 -Name "Aigerim Nurlanova" -Department Office -WhatIf
   .\New-TauUser.ps1 -Name "Aigerim Nurlanova" -Department Office
   .\New-TauUser.ps1 -Name "Aigerim Nurlanova" -Department Office   # second run
   ```
   **Check:** `-WhatIf` prints `What if:` lines and creates nothing; second runs print only
   "exists" / "already in" lines; `Get-LocalGroupMember Tau-Office` lists `WIN-OFFICE01\aigerimn`;
   signed in as aigerimn, `net use S: \\srv-tau01\share` completes and `S:\office` is writable. (03, 04, 05)
8. **Inventory:** `.\Get-TauInventory.ps1`
   **Check:** a table with `WIN-OFFICE01`, `RAM_GB` about 4, `C_Free_GB`; the file
   `C:\TauData\Inventory\inventory.csv` exists. VirtualBox VMs report serial `0`, real PCs show
   the vendor serial. (06)
9. **Nightly backup:**
   ```bash
   sudo install -m 0750 ~/backup-share.sh /usr/local/sbin/backup-share.sh
   sudo nano /etc/systemd/system/tau-backup.service   # paste unit from the script header
   sudo nano /etc/systemd/system/tau-backup.timer     # paste timer from the script header
   sudo systemctl daemon-reload && sudo systemctl enable --now tau-backup.timer
   sudo systemctl start tau-backup.service            # run once now
   ```
   **Check:** `systemctl list-timers tau-backup.timer` shows the next run at 02:30;
   `sudo tail -3 /var/log/tau-backup.log` ends with `done: 1 archives kept`; restore test:
   `sudo mkdir -p /tmp/restore && sudo sh -c 'tar -xzf "$(ls /srv/backup/share-*.tar.gz | tail -1)" -C /tmp/restore' && sudo ls /tmp/restore/share`
   lists `office users`. (07, 08)

## Floor PC baseline

10. **Shared floor account and snapshot.** Server: `sudo ~/new-tau-user.sh floor floor && sudo smbpasswd -a floor`.
    Windows, as admin:
    ```powershell
    New-LocalUser -Name floor -FullName "Roastery floor (shared)" -Password (Read-Host -AsSecureString "Password")
    Add-LocalGroupMember -SID S-1-5-32-545 -Member floor
    ```
    Sign in as `floor`, run `net use S: \\srv-tau01\share\floor /user:floor /persistent:yes`
    (tick "Remember my credentials"), install Artisan, shut down. On the host:
    `VBoxManage snapshot WIN-OFFICE01 take floor-baseline`.
    **Check:** `VBoxManage snapshot WIN-OFFICE01 list` shows `Name: floor-baseline`; after a restore
    (runbook 01, lab equivalent) `S:` reconnects at sign-in. (09, 10)
11. **Runbook test:** each member follows one runbook they did not write, on purpose-broken
    lab (stop `smbd`, fill `/srv/backup`, restore the snapshot). **Check:** Verify section of
    each runbook passes; unclear steps were fixed in PR #12. (11, 12)
