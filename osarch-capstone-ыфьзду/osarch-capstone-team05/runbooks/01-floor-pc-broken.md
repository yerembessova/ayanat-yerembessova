# Runbook 01: Roastery-floor PC is broken

**Goal:** roasting can continue within 15 minutes. No data is lost, because roast logs are
saved on the server (`S:\floor`), not on the PC.

## Symptom

- The floor PC does not start, shows a blue screen, or loops on "Preparing Automatic Repair".
- Or it starts, but Artisan (roast logger) does not open or cannot save to `S:`.

## Who notices

The head roaster at the start of a shift. They call the owner (or the person on IT duty).

## Check

1. **Does it start at all?** Press power, wait 2 minutes.
   Expected: Windows sign-in screen with the account `floor`. If not: go to Fix B.
2. **Sign in as `floor`** (password: owner's password manager, entry "Floor PC").
   Expected: desktop with the Artisan icon and drive `S:` in File Explorer.
3. **Is it the network or the PC?** Open PowerShell (Start, type `powershell`) and run:
   ```powershell
   Test-NetConnection srv-tau01 -Port 445
   ```
   Expected: `TcpTestSucceeded : True`. If `False`, the PC is fine, the share is not:
   go to [runbook 02](02-share-unreachable.md).
4. **Is the disk full?**
   ```powershell
   Get-PSDrive C | Select-Object Used, Free
   ```
   Expected: `Free` above 10 GB (shown in bytes, e.g. `52345678848`). If almost 0: Fix A, step 2.

## Fix

**Fix A - PC starts but misbehaves (try once, 5 minutes max):**
1. Restart: Start > Power > Restart. Sign in as `floor`, open Artisan.
2. If the disk was full: empty `C:\Users\floor\Downloads` and the Recycle Bin, restart.
3. Still broken: go to Fix B. Do not spend longer on repair during a shift.

**Fix B - swap in the spare (about 15 minutes):**
1. Take the box labelled **FLOOR-PC02 (spare)** from the office cupboard.
2. Unplug from the broken PC: power, network cable, monitor, USB cable of the roaster
   thermocouple. Note the USB port (photo with a phone).
3. Mount the spare on the bracket and plug the same cables into the same ports.
4. Power on, sign in as `floor`.
5. Put a red "BROKEN - do not use" note on the old PC and give it to the owner.

**Lab equivalent** (the VM plays the floor PC), on the host:
```
VBoxManage controlvm WIN-OFFICE01 poweroff
VBoxManage snapshot WIN-OFFICE01 restore floor-baseline
VBoxManage startvm WIN-OFFICE01
```
Expected: `Restoring snapshot 'floor-baseline' ... 100%`, then the VM starts.

## Verify

1. `S:` opens and shows the folder of today's roasts.
2. In PowerShell: `New-Item S:\restore-test.txt` then `Remove-Item S:\restore-test.txt`.
   Expected: no red error text.
3. Artisan opens, shows a live temperature reading from the roaster, and the last
   saved profile from `S:\floor` loads.

## Prevent

- First Monday of the month: power on the spare, run Windows Update, restart, power off.
  Write the date on the label.
- After any change to the floor setup (new Artisan version): take a new image / snapshot
  `floor-baseline`.
- Re-image the broken PC from the server image within a week, so a spare exists again.
