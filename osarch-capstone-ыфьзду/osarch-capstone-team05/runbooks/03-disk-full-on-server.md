# Runbook 03: Disk full on srv-tau01

## Symptom

- Saving to `S:` fails with "There is not enough space on the disk".
- `/var/log/tau-backup.log` shows `[ERROR] not enough space on /srv/backup`.
- Samba stops or behaves strangely (it needs free space on `/` for its own files).

## Who notices

The designer first (large files), or whoever reads the backup log on Monday.

## Check

All on the server (console, or `ssh -p 2210 tauadmin@127.0.0.1` in the lab).

1. Which disk is full?
   ```bash
   df -h / /srv/backup
   ```
   Expected (healthy): `Use%` below 80% on both. Note which one is high.
2. Is the backup disk actually mounted?
   ```bash
   findmnt /srv/backup
   ```
   Expected: a header line, then `/srv/backup /dev/sdb ext4 rw,relatime`. No output = not mounted
   (the backup script then refuses to run, see the log).
3. If `/` is full - what is big?
   ```bash
   sudo du -xh --max-depth=2 /srv/share /var | sort -h | tail -10
   sudo journalctl --disk-usage
   ```
   Expected: share folders are the biggest; journal under 500 MB.
4. If `/srv/backup` is full - how many archives?
   ```bash
   sudo ls -lh /srv/backup
   ```
   Expected: at most 7 files `share-YYYY-MM-DD_HHMM.tar.gz`, no `*.part` files.

## Fix

- **Backup disk not mounted (step 2):** `sudo mount -a`, then `findmnt /srv/backup` again.
  If it fails, `sudo dmesg | tail -20` shows disk errors: tell the owner, the disk may be dying.
- **Logs too big (step 3):** `sudo journalctl --vacuum-size=200M` and `sudo apt clean`.
- **Share too big (step 3):** do not delete other people's files. Send the owner the top-10
  list; the folder owner moves old projects to the USB archive drive.
- **Backup disk full (step 4):** delete leftover `*.part` files, then the oldest archive only:
  ```bash
  sudo find /srv/backup -maxdepth 1 -name '*.part' -delete
  sudo ls /srv/backup                  # names sort by date: the first share-* is the oldest
  sudo rm /srv/backup/share-<oldest-date>.tar.gz
  ```

## Verify

1. `df -h / /srv/backup` - both below 80%.
2. Run the backup now and read the result:
   ```bash
   sudo systemctl start tau-backup.service
   sudo tail -3 /var/log/tau-backup.log
   ```
   Expected: last line `[INFO] done: 7 archives kept` (or fewer, after a cleanup).
3. Save a test file to `S:` from a Windows PC.

## Prevent

- Every Monday whoever is on IT duty runs `sudo tail -3 /var/log/tau-backup.log` and
  `df -h / /srv/backup`, and writes the two `Use%` numbers in the IT notebook.
- If the share keeps growing over 60% of the disk, buy a bigger disk before it is urgent
  (the inventory and `df` history show the trend).
- The backup script already refuses to run when `/srv/backup` is not mounted, so it cannot
  fill the system disk by mistake.
