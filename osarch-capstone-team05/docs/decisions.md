# Decisions

## Decision 1: Lab network type

**Date:** 2026-04-02

**Considered:**
- *Host-only*: VMs see each other and the host, but have no Internet, so no Windows or
  apt updates without a second adapter.
- *Bridged*: VMs join the real network (university Wi-Fi or home router). Addresses depend
  on that network, the university Wi-Fi blocks bridged clients, and our Samba server would
  be visible to strangers.
- *NAT Network*: a private subnet shared by the VMs, with NAT to the Internet.

**Chose:** VirtualBox NAT Network `tau-net`, 10.20.0.0/24, DHCP off, server static at
10.20.0.10, Windows static at 10.20.0.21. SSH from the host via port forward 2210 -> 22.
(UTM on Mac: "Shared Network" mode gives the same result.)

**Why:** It is the only option that gives fixed addresses we control, VM-to-VM traffic and
Internet for updates at the same time, and it works the same on every team member's
laptop and network. It also matches the real office plan (one private subnet behind a router).

**Cost:** 0 KZT. About 1 hour extra to set up and document the port forward.

## Decision 2: Fast restore of the roastery-floor PC

**Date:** 2026-04-29

**Considered:**
- *Reinstall Windows from USB* when it breaks: 2-3 hours with drivers and Artisan; nobody
  in the office can do it alone.
- *Disk image on the server* (Clonezilla), restored onto the same PC: about 30-40 minutes,
  but only if the hardware is fine.
- *Pre-imaged cold spare*: a second identical mini PC on the shelf, plus the same image.

**Chose:** A cold spare (FLOOR-PC02) prepared from the same image as FLOOR-PC01, kept
switched off in the office cupboard and updated once a month. No data lives on the floor
PC; everything is on `S:\floor`. In the lab this is simulated by the snapshot `floor-baseline`.

**Why:** It is the only option where a non-IT person can restore service in about 15 minutes
(unplug, plug in, log in) and it also covers hardware failure. See runbook 01.

**Cost:** 250 000 KZT for the spare and about 1 hour per month to patch it.

## Decision 3: Backup target and rotation

**Date:** 2026-04-21

**Considered:**
- *Same disk as the share*: free, but one disk failure loses both.
- *Separate disk in the server*: survives a share-disk failure, not theft or fire.
- *Cloud storage*: offsite, but a monthly fee in foreign currency and the office upload
  speed makes restores slow.

**Chose:** Nightly `tar.gz` to a separate disk (`/srv/backup`), keep the newest 7 archives.
Once a week the owner copies the newest archive to a USB drive kept at home.

**Why:** Covers the likely failures (deleted file, failed disk) at almost no running cost;
the weekly USB copy covers theft or fire. Rotation counts archives instead of age, so a
week of failed backups never deletes the last good ones.

**Cost:** Backup disk is in the server quote; USB drive 2 TB about 40 000 KZT; 5 minutes a
week of the owner's time.
