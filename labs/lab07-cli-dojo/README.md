# Lab 7 — CLI dojo
Pair: Yan + solo (done at home) · Started: 18:55 · Finished: 19:15

| # | Challenge | Command | Time |
|---|---|---|---|
| 1 | Print the full path of the folder you are in | `cd` | 18:56 |
| 2 | Make `C:\dojo\a\b\c` with one command | `mkdir C:\dojo\a\b\c` | 18:57 |
| 3 | Write today's date into `C:\dojo\info.txt` | `date /t > C:\dojo\info.txt` | 18:57 |
| 4 | Add the computer name to the end of that file, then print the file | `hostname >> C:\dojo\info.txt && type C:\dojo\info.txt` | 18:58 |
| 5 | Print your home folder and computer name from environment variables | `echo %USERPROFILE% %COMPUTERNAME%` | 18:59 |
| 6 | List every `.exe` in `C:\Windows\System32` whose name starts with "net" | `dir C:\Windows\System32\net*.exe` | 18:59 |
| 7 | Count the `.dll` files in System32 — one number on the screen | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` | 18:59 |
| 8 | Show only your IPv4 address and default gateway lines | `ipconfig \| findstr "IPv4 Default"` | 19:00 |
| 9 | Show the MAC address of your network adapter | `getmac` | 19:00 |
| 10 | Ping your default gateway exactly two times | `ping -n 2 fe80::2%6` | 19:15 |
| 11 | Find the IP address of ubuntu.com and which DNS server answered | `nslookup ubuntu.com` | 19:03 |
| 12 | Show the route to 8.8.8.8 without name lookups | `tracert -d 8.8.8.8` | 19:03 |
| 13 | Show which PID is listening on port 135 | `netstat -ano \| findstr :135` | 19:04 |
| 14 | Turn that PID into a program name — one command | `tasklist /fi "PID eq 556"` | 19:04 |
| 15 | Start Notepad, then end it from the command line | `start notepad` / `taskkill /im notepad.exe` | 19:05 |
| 16 | List every `svchost.exe` with the services running inside it | `tasklist /svc /fi "IMAGENAME eq svchost.exe"` | 19:06 |
| 17 | Read the help. List the files in `C:\Windows\logs` (and below) changed in the last 7 days | `forfiles /p C:\Windows\Logs /s /d -7 /c "cmd /c if @isdir==FALSE echo @path"` | 19:08 |
| 18 | Show when this machine last booted — one line only (Administrator) | `systeminfo \| findstr /C:"System Boot Time"` | 19:09 |
| 19 | Read the help. Mirror `C:\dojo` to `C:\dojo-copy`, skip `.txt` files, and write a log file | `robocopy C:\dojo C:\dojo-copy /mir /xf *.txt /log:C:\dojo\robocopy.log` | 19:09 |
| 20 | Check the protected system files without repairing them, and write what the result means (Administrator) | `sfc /verifyonly` (Result: "Windows Resource Protection did not find any integrity violations." — all protected system files are intact and uncorrupted) | 19:14 |

## Read the help
- 17: `forfiles /?` — the switches used were `/p` (path), `/s` (subdirectories), `/d` (select by date), and `/c` with `@isdir` to filter out folders and show only files.
- 19: `robocopy /?` — the switches used were `/mir` (mirror directory tree), `/xf` (exclude files matching pattern), and `/log:` (write status to log file).

## Five hardest
`evidence/output-for-five-hardest.txt` — output of challenges 7, 13, 16, 19, 20.

## What did not work the first time
- Challenge 14: ran `tasklist /fi 556` without the field name and quotes, got `ERROR: The search filter cannot be recognized.` Fixed by using `tasklist /fi "PID eq 556"`.
- Challenge 17: `forfiles /p C:\Windows\Logs /s /d -7` initially listed directories (`"Telephony"`), fixed by adding `/c "cmd /c if @isdir==FALSE echo @path"`.
- Typo `time /r` instead of `time /t` prompted for a new system time.

## AI use
Used AI assistant to clarify Windows CMD filter syntax (`findstr`, `tasklist /fi`, `forfiles /c`) and help format the markdown table.

