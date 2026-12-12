# Lab 8 — Bandit 0–12, and your first bash script

Pair:Ayanat + Anuarhan           Driver first half: Ayanat
Machine:ubuntu
Date:12/12/2026

##Levels
|level|Commands|Reasoning|
| --- | --- | --- |
|0 → 1|`cat readme`| The level page says the password is in a file called readme in the home folder; ls showed it.|
|1 → 2|`cat ./-`|cat - reads standard input, so I gave a path starting with ./ to make "-" a file name.|
|2 → 3|`cat ./'--spaces in this filename--'`|The quotes tell the shell this is one filename, not three separate arguments and i use './' beacause there was dashes|
|3 → 4|`cd inhere`,`cat ...Hiding-From-You`|In level, it was mentioned that the file is hidden in the `inhere` directory, so `cd` helped me get in.|
|4 → 5|`cd inhere`,`cat ./-file07`|There were many files in the `inhere` directory, so I went into each one.|
|5 → 6|`cd inhere`, `find ./inhere -type f -size 1033c ! -executable`,`cat ./inhere/maybehere07/.file2`, |There were too many files to check manually, so I used the `find` command.|
|6 → 7|`find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null`,`cat /var/lib/dpkg/info/bandit7.password`| Filtering was required to get to the password through the access errors.|
|7 → 8|`grep millionth data.txt`|This command is used to quickly search through a large text file and print only the line containing millionth instead of manually scrolling through or reading every line by hand.|
|8 → 9|`sort data.txt \| uniq -u`|sort groups identical lines together so uniq -u can compare adjacent lines and print only the single line that appears once in data.txt.|
|9 → 10|`strings data.txt \| grep "="`|strings extracts readable text from data.txt so you can skip the binary noise, and grep "=" filters those lines down to the ones containing = signs where the password sits.|
|10 → 11|`base64 -d data.txt`|We used base64 -d because data.txt stores the password in Base64 encoding and the -d flag decodes it back into readable plain text.|
|11 → 12|`cat data.txt \| tr 'A-Za-z' 'N-ZA-Mn-za-m'`|The tr command is used to decode the ROT13-encrypted text inside data.txt by shifting every uppercase and lowercase letter 13 places forward in the alphabet to reveal the readable password.|
|12 → 13|`zcat data8.bin` This is the final command, because I had to enter a whole lot of commands to get to the password.|we need to copy data.txt into a new directory under /tmp, convert the hexdump back into binary with xxd -r, and repeatedly check and unpack each layer until you get plain text.|

## The script

The `scripts/bandit.sh` script automates connecting to any OverTheWire Bandit level from 0 to 12 via SSH. It is called from the terminal by passing the target level number as a single argument (for example, `./scripts/bandit.sh 5`). 

The script includes three validation checks before running SSH:
1. **Argument count check (`[ "$#" -ne 1 ]`):** Ensures that exactly one argument is provided so the script does not run with missing or extra parameters.
2. **Numeric format check (`[[ "$level" =~ ^[0-9]+$ ]]`):** Verifies that the input consists only of digits and prevents passing invalid strings or flags into the SSH command.
3. **Level range check (`[ "$level" -lt 0 ] || [ "$level" -gt 12 ]`):** Restricts the input to the completed levels (0–12) so the script only attempts valid connections.

This script replaces all the repetitive manual `ssh banditN@bandit.labs.overthewire.org -p 2220` commands used across levels 0–12 in the table above.

## What did not work the first time

At first, I tried to run `sudo apt install shellcheck` while still inside the remote `bandit0@bandit` SSH session, which failed with a permission error. That error taught me to pay attention to the terminal prompt (`bandit0@bandit` vs. `yan@lab01-yerembessova`) to distinguish between the remote game server and my local Ubuntu VM, so I exited the remote session (`exit`) and installed the package locally.

## Evidence
- [labs/lab08-bandit/evidence/script-run-level-5.txt](https://github.com/yerembessova/ayanat-yerembessova/blob/main/labs/lab08-bandit/evidence/script-run-level-5.txt) — the script connecting as bandit5
- [evidence/script-run-no-argument.txt](https://github.com/yerembessova/ayanat-yerembessova/blob/main/labs/lab08-bandit/evidence/script-run-no-argument.txt) — the refusal and its exit code
- [evidence/shellcheck-clean.txt](https://github.com/yerembessova/ayanat-yerembessova/blob/main/labs/lab08-bandit/evidence/shellcheck-clean.txt) — ShellCheck with no findings
