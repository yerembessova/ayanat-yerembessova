# Lab 9 — The help-system scavenger hunt

Pair:Ayanat + Anuarhan Driver first half:Ayanat
Machine:VM Windows 11
Date:23/12/2026

# 15 questions:
## Q1 - stop a service
**Answer:** The cmdlet is Stop-Service, and the parameter is -Force
**Path:** `Get-Command -Verb Stop` -> `Get-Help Stop-Service -Examples` -> `Get-Help Stop-Service -Parameter Force`
## Q2 - lists the contents of a folder
**Answer:** The cmdlet is Get-ChildItem, and the parameter is -Recurse
**Path:** ` Get-Command -Verb Get` -> `Get-Help Get-ChildItem -Examples` -> `Get-Help Get-ChildItem -Parameter Recurse`
## Q3 - show hidden files by default 
**Answer:** The -Force parameter shows hidden files. Yes, there is another way: you can also use -Attributes Hidden (or -Attributes !Directory+Hidden).
**Path:** `Get-Help Get-ChildItem -Full` -> `Get-Help Get-ChildItem -Parameter Force` -> `Get-Help Get-ChildItem -Parameter Attributes`
## Q4 - shows the 20 newest events from the System log
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20`
**Path:** `Get-Help Get-WinEvent -Examples` -> `Get-Help Get-WinEvent -Parameter LogName` -> `Get-Help Get-WinEvent -Parameter MaxEvents` -> `Get-WinEvent -LogName System -MaxEvents 20`
## Q5 - Does the -Name parameter of Get-Process accept wildcards such as svc*?
**Answer:** Yes, it accepts wildcards. The line : Accept wildcard characters?-true
**Path:** `Get-Help Get-Process -Examples` -> `Get-Help Get-Process -Parameter Name`
## Q6 - every other alias of gci
**Answer:** gci is an alias for Get-ChildItem. The other aliases : dir and ls
**Path:** `Get-Alias gci` -> `Get-Alias -Definition Get-ChildItem`
## Q7 - List every cmdlet whose noun is Item. How many are there?
**Answer:** Clear-Item, Copy-Item, Get-Item, Invoke-Item, Move-Item, New-Item, Remove-Item, Rename-Item, Set-Item.  Total : 9
**Path:** `Get-Command -Noun Item`
## Q8 - Approved verb
**Answer:** Its verb should be `New`, beacause `Create` is not an approved verb. 
**Path:** `Get-Command -Verb New`
## Q9 - Which properties of a process object hold its memory use? Name at least three.
**Answer:** WorkingSet , VirtualMemorySize and and PagedMemorySize .
**Path:** `Get-Process | Get-Member`
## Q10 - full type name of the objects that Get-Service returns?
**Answer:** System.ServiceProcess.ServiceController
**Path:** `Get-Service | Get-Member`
## Q11 -  Comparison operators about_ topic
**Answer:** The topic is about_Comparison_Operators, and the case-sensitive equality operator is -ceq.
**Path:** `Get-Help about_*comparison*` -> `Get-Help about_Comparison_Operators`
## Q12 - Test TCP port 443
**Answer:** The cmdlet is Test-Connection. Command: Test-Connection example.com -TcpPort 443
**Path:** `Get-Command *connection*` -> `Get-Help Test-Connection -Parameter TcpPort` -> `Get-Help Test-Connection -Examples`
## Q13 - -WhatIf and its about_ topic
**Answer:** -WhatIf shows what would happen if the cmdlet runs without actually executing the changes. It is explained in about_CommonParameters.
**Path:** `Get-Help about_*common*` -> `Get-Help about_CommonParameters`
## Q14 - Write to CSV without overwriting
**Answer:** The cmdlet is Export-Csv, and the parameter is -NoClobber
**Path:** `Get-Command *csv*` -> `Get-Help Export-Csv -Parameter NoClobber`
## Q15 - Current execution policy & changing it for user
**Answer:** The cmdlet to change it is Set-ExecutionPolicy, and the parameter value to change it only for your user is -Scope CurrentUser
**Path:** `Get-Command *ExecutionPolicy*` -> `Get-Help Get-ExecutionPolicy -Examples` -> `Get-Help Set-ExecutionPolicy -Parameter Scope`

#for step 4:
• Q1 (Stop a service):
	• CMD Command: sc stop <ServiceName> (or net stop <ServiceName>).
	• Help used: help -> sc /? -> sc stop /?
	• What could not be found: Unlike PowerShell's -Force, sc stop has no single flag in sc stop /? to force-stop a service when other services depend on it (you have to manually stop dependent services first or use net stop).
• Q2 (List folder contents recursively):
	• CMD Command: dir /s
	• Help used: help -> help dir (or dir /?)
	• Finding: Found directly in dir /? (/S Displays files in specified directory and all subdirectories.).
• Q3 (Show hidden files):
	• CMD Command: dir /a:h (or dir /ah)
	• Help used: dir /?
	• Finding: Found under /A attributes in dir /? (H  Hidden files).
