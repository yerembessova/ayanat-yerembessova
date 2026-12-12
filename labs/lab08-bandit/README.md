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
|8 → 9|`sort data.txt | uniq -u`|sort groups identical lines together so uniq -u can compare adjacent lines and print only the single line that appears once in data.txt.|
|9 → 10|`strings data.txt | grep "="`|strings extracts readable text from data.txt so you can skip the binary noise, and grep "=" filters those lines down to the ones containing = signs where the password sits.|
|10 → 11|`base64 -d data.txt`|We used base64 -d because data.txt stores the password in Base64 encoding and the -d flag decodes it back into readable plain text.|
|11 → 12|`cat data.txt | tr 'A-Za-z' 'N-ZA-Mn-za-m'`|The tr command is used to decode the ROT13-encrypted text inside data.txt by shifting every uppercase and lowercase letter 13 places forward in the alphabet to reveal the readable password.|
|12 → 13|`zcat data8.bin` This is the final command, because I had to enter a whole lot of commands to get to the password.|To go from Bandit Level 12 to Level 13, copy data.txt into a new directory under /tmp, convert the hexdump back into binary with xxd -r, and repeatedly check and unpack each layer until you get plain text.|
