# Decisions

## Decision 1: Lab network type

**Date:** 13.12.2026

## Decision 1: Сбор логов входа со всех машин на одну Linux-ноду
* **considered:** Ручное копирование файлов логов по расписанию, Установка тяжелых корпоративных систем сбора логов, Легковесная автоматическая отправка событий
* **chose:** Легковесная автоматическая отправка событий
* **why:** ручной сбор логов будет занимать много времени а установка тяжёлых корпо систем будет очень дорого, поэтому у нас остаётся самый оптимальный выбор - Легковесная автоматическая отправка событий
* **cost:** 0 тг (внедрение ПО)

## Decision 2: Защита собранных логов от изменения или удаления
* **considered:** фиксация КАЖДОГО изминения, отправка логов по почте или центральный файл на Linux с жесткими правами доступа, отправлять логи в реальном времени на выделенный сервер сбора 
* **chose:** 
* **why:** 
* **cost:** 

## Decision 3: 
* **considered:** 
* **chose:** 
* **why:** 
* **cost:**

## Decision 4: 
* **considered:** 
* **chose:** 
* **why:** 
* **cost:** 


* **Considered:** Standard NAT, Bridged Adapter, Host-Only Adapter, NAT Network.
* **Chose:** Shared NAT Network (`10.0.2.0/24`).
* **Why:** Standard NAT isolates VMs from each other; Bridged Adapter depends on unstable university/public Wi-Fi DHCP leases and firewall blocks; Host-Only lacks internet access for package installation. NAT Network provides stable internal IPs and internet access simultaneously.
* **Cost:** 0 KZT (built-in hypervisor feature; minimal CPU/RAM overhead).

## Decision 2: Node-to-Node Automation & Log Transport Protocol
* **Considered:** Manual file sharing (SMB/USB), Custom Python TCP sockets, OpenSSH + Syslog/WinRM.
* **Chose:** OpenSSH (for cross-node script execution/file transfer) and structured log forwarding over the internal network.
* **Why:** OpenSSH is natively supported on both modern Ubuntu and Windows 11, eliminates the need to write custom socket servers, and provides encrypted authentication out of the box.
* **Cost:** 0 KZT (open-source / native OS components).

