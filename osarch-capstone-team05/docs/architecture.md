System Architecture — Tenge Flow
1. Project Overview
Tenge Flow is a fintech company that needs a centralized system to monitor employee logins and generate weekly hardware inventory reports.
The environment contains:
- One Windows virtual machine.
- One Ubuntu Server virtual machine.
- One Windows host machine.
The Ubuntu Server will be used as the central Linux node for collecting and managing system information.
2. Network Architecture
Network Diagram
              Windows Host Machine
                 192.168.56.1
                       |
                       |
              VirtualBox Network
                       |
              -------------------
              |                 |
              |                 |
        Ubuntu Server VM    Windows VM
          Linux Node        Windows Node
          10.0.2.3           10.0.2.4
              |                 |
              -------------------
                 Network Tests
                 Successful
IP Address Table
Machine Operating System IP Address Role
Host Windows 192.168.56.1 Main physical machine
VM 1 Ubuntu Server 26.04.1 LTS 10.0.2.3 Linux node and central logging
VM 2 Windows 10.0.2.4 Windows node
3. Network Connectivity Test
Connectivity was tested using the ping command.
Test Result Packet Loss
Ubuntu → Host Successful 0%
Ubuntu → Windows VM Successful 0%
Windows VM → Ubuntu Successful 0%
Both virtual machines successfully communicated with each other.
Commands Used
Ubuntu:
ping -c 4 192.168.56.1
ping -c 4 10.0.2.4
Windows PowerShell:
ping 10.0.2.3
All tests returned 4 successful replies out of 4 packets.
4. Main System Responsibilities
Ubuntu Server
- Central Linux node.
- Collects login information from Windows and Linux.
- Stores collected logs.
- Runs weekly inventory reporting.
- Stores inventory CSV files.
Windows VM
- Represents an employee workstation.
- Generates Windows login events.
- Sends relevant login information to the Ubuntu Server.
- Provides hardware information for inventory reports.
Host Machine
- Runs VirtualBox and both virtual machines.
- Provides the environment for testing and development.
5. Planned Implementation
The following features will be implemented:
1. Centralized login event collection.
2. Employee account creation on both operating systems.
3. Hardware inventory collection.
4. Automatic weekly inventory reports.
5. Scheduled tasks and log files.
6. Backup and cleanup procedures.
6. Network Verification
The initial network connectivity requirement for Milestone 1 has been completed.
Evidence screenshots are stored in:
evidence/
Further configuration will be documented as the project develops.
