# Decisions

## Decision 1: Lab network type

**Date:** 13.12.2026

## Decision 1: Collecting login logs from all machines onto a single Linux node
* **considered:** Manual scheduled copying of log files, deployment of heavy enterprise log management systems (SIEM), or lightweight automated event forwarding.
* **chose:** Lightweight automated event forwarding.
* **why:** Manual log collection is too time-consuming and error-prone for audit compliance, while deploying heavy enterprise systems is prohibitively expensive and resource-intensive for a 15-person team. Lightweight automated event forwarding provides the most optimal, real-time balance.
* **cost:** 0 KZT (native OS tools and open-source software).

## Decision 2: Protecting collected logs from modification or deletion
* **considered:** Logging every modification locally, sending logs via email, or storing logs in a centralized file on Linux with strict access permissions and real-time forwarding to a dedicated collection server.
* **chose:** Logging every modification and forwarding logs in real time to a dedicated log collection server with strict access controls.
* **why:** Combining real-time remote forwarding with strict file permissions on a dedicated server is significantly more efficient and tamper-resistant, ensuring log integrity for financial audits.
* **cost:** 0 KZT. (Free & Open-Source Software)

## Decision 3: Login events from the Windows and Linux nodes collected on one Linux node
* **considered:** Leaving local system clocks unchanged, synchronizing clocks manually, or configuring automatic NTP synchronization with a unified time zone (e.g., UTC or Asia/Almaty).
* **chose:** Leaving local system clocks unchanged.
* **why:** All company workstations and servers are physically located in Almaty, and Kazakhstan operates under a single unified time zone nationwide (`UTC+5`).
* **cost:** 0 KZT. (No Additional Hardware)

## Decision 4: a weekly inventory report produced automatically
* **considered:** Maintaining a manual spreadsheet in Excel/Google Sheets, generating unstructured `.txt` files, or running an automated scheduled script (PowerShell + Bash) weekly to poll all machines and merge hardware/OS data into a single structured CSV file.
* **chose:** Automated scheduled script (PowerShell + Bash) generating a unified CSV report.
* **why:** CSV files are lightweight, easily opened in Excel by managers and auditors, and completely eliminate human error when recording hardware specifications and serial numbers.
* **cost:** 0 KZT. (No Additional Hardware)
