# Hardware standard - Tenge Flow

Three user roles plus the central log collector server and UPS. One model per role, so spare parts, drivers, OS images, and onboarding scripts are the same for everyone in that role.

> Note: Every price below is from a real listing checked on the stated date at a Kazakhstani vendor (links/screenshots archived in `evidence/`).

## Standard

| Role | Qty | Model | Key specs | Price KZT (each) | Vendor | Date checked |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Developers | 6 | Lenovo IdeaPad Slim 5 16AKP10 (`83HY000HRK`) | Ryzen AI 7 350, 32 GB, 1 TB NVMe SSD, Ubuntu 24.04 LTS | 544 414 | ITmag.kz | 2026-12-26 |
| Analysts | 3 | ASUS Vivobook 15 (`X1504MA-BQ257W`) | Core 5, 16 GB, 512 GB NVMe SSD, Windows 11 Home -> Pro upgrade | 499 990 | Technodom | 2026-12-26 |
| Support, Compliance & Management | 6 | ASUS Vivobook 15 (`X1504MA-BQ943W`) | Core i5-1334U, 8 GB, 256 GB NVMe SSD, Windows 11 Home -> Pro upgrade | 309 990 | Technodom | 2026-12-26 |
| Log & Inventory Server | 1 | DEXP MINI ENTRY Mini PC | Intel N100, 8 GB DDR4, 256 GB NVMe SSD, Ubuntu Server 24.04 LTS | 176 890 | DNS (`dns-shop.kz`) | 2026-12-26 |
| UPS for server | 1 | APC Back-UPS 650VA (`BV650I-GR`) | 375 W, surge protection, keeps collector online during outages | 45 990 | Technodom | 2026-12-26 |

**Total: 6 849 274 KZT** (`6 x 544 414 + 3 x 499 990 + 6 x 309 990 + 176 890 + 45 990`). The Windows 11 Home -> Pro upgrades (needed for BitLocker and Local Security Policy auditing) are an extra license cost.

## Why, per role

* **Developers.** Local Docker containers, payment microservices, and test databases need 32 GB RAM and a 1 TB SSD. Purchased without pre-installed Windows (`No OS`) to avoid wasted license fees, because all 6 developer laptops run Ubuntu 24.04 LTS with LUKS disk encryption.
* **Analysts.** Large SQL exports, financial models, and BI dashboards need 16 GB RAM and a 512 GB SSD to avoid disk swapping. Windows 11 Pro provides native corporate BI compatibility, BitLocker encryption, and centralized login auditing.
* **Support, Compliance & Management.** Ticketing systems, CRM, regulatory audit logs, and office apps run smoothly on a mid-range Core i5 with 8 GB RAM and a 256 GB SSD. All 6 share one exact SKU: one driver pack, one onboarding script, and Windows 11 Pro for BitLocker and audit event logging (`4624`/`4625`).
* **Log & Inventory Server.** Collecting SSH/Windows authentication logs and running a weekly CSV inventory script is network- and disk-bound, not CPU-bound. A silent, low-power Intel N100 mini PC running Ubuntu Server 24.04 LTS stays on 24/7 in the server closet with minimal electricity cost, while the UPS prevents log corruption during Almaty power dips.

