# Hardware standard - Tau Coffee

Three user roles plus the server. One model per role, so spare parts, drivers and
instructions are the same for everyone in that role.

> Sample note: the prices below are illustrative and rounded. In your project every price
> must be a real listing you checked, with the vendor, the date and a link or screenshot.

## Standard

| Role | Qty | Model | Key specs | Price KZT (each) | Vendor | Date checked |
|------|-----|-------|-----------|------------------|--------|--------------|
| Office (owner, accounting) | 3 | Lenovo ThinkPad E14 Gen 6 | Core Ultra 5 125U, 16 GB, 512 GB SSD, Windows 11 Pro | 460 000 | Technodom | 2026-04-07 |
| Design | 1 | Lenovo IdeaPad Pro 5 16 | Ryzen 7 8845HS, 32 GB, 1 TB SSD, 2.5K 100% sRGB, Windows 11 Home -> Pro upgrade | 650 000 | Sulpak | 2026-04-07 |
| Design monitor | 1 | Dell UltraSharp U2724D | 27", 2560x1440, 100% sRGB, USB-C hub | 220 000 | Alser | 2026-04-07 |
| Floor PC (+1 cold spare) | 2 | Lenovo ThinkCentre neo 50q Gen 4 | Core i3-1215U, 8 GB, 256 GB SSD, Windows 11 Pro, VESA mount | 250 000 | Shop.kz | 2026-04-08 |
| Server | 1 | Dell PowerEdge T150 | Xeon E-2314, 16 GB ECC, 2 x 2 TB HDD (RAID 1) + 1 x 2 TB backup disk | 1 590 000 | Dell partner, Almaty (written quote) | 2026-04-09 |
| UPS for server | 1 | APC Back-UPS Pro 1500 VA | 865 W, USB for safe shutdown | 190 000 | Technodom | 2026-04-07 |

**Total: 4 530 000 KZT** (3 x 460 000 + 650 000 + 220 000 + 2 x 250 000 + 1 590 000 + 190 000).
The Windows 11 Home -> Pro upgrade for the design laptop is an extra licence cost.

## Why, per role

- **Office.** Accounting software (1C) and a browser: a mid-range CPU and 16 GB are
  enough for 4-5 years. Business line (ThinkPad) for the keyboard, the 3-year warranty
  option and Windows 11 Pro (BitLocker, local policy). All three identical: one
  driver set, one set of instructions.
- **Design.** Photo editing and layouts for packaging and Instagram need 32 GB RAM and a
  colour-accurate screen. A laptop, because the designer shoots photos in the roastery
  and at cafes; the external 27" monitor is for desk work.
- **Floor PC.** Runs only the roasting logger (Artisan) and a browser, so the cheapest
  supported Windows 11 PC is fine. A mini PC on a VESA bracket keeps it off the dusty
  bench. Two are bought: the second is a pre-imaged cold spare (decision 2), because a
  stopped roaster costs more per hour than the spare.
- **Server.** A real small server instead of a desktop: ECC memory and RAID 1 protect
  the only copy of company files, and the third disk holds the nightly backups
  (decision 3). 16 GB is generous for Samba; it leaves room for later services.
  The UPS lets it shut down cleanly during Almaty power cuts.
