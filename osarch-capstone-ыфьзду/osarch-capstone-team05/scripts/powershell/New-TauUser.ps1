<#
.SYNOPSIS
    Onboards a new Tau Coffee employee on a Windows node.

.DESCRIPTION
    Purpose : create a local account, add it to Users and to the department
              group (Tau-Office, Tau-Design, Tau-Management), create a private
              data folder, and log every action to C:\TauData\Logs.
    Idempotent: running it twice for the same person changes nothing the
              second time; each step reports "already exists".
    Why PowerShell: local users, groups and NTFS permissions are Windows
              objects. PowerShell manages them natively (LocalAccounts module)
              and gives -WhatIf for free, with no extra software.
    The shared roastery-floor account is a one-time setup, see
    evidence/deployment-walkthrough.md step 10, not this script.

.PARAMETER Name
    Full name in Latin letters, e.g. "Aigerim Nurlanova". The user name is the
    first name plus the first letter of the surname: aigerimn.

.PARAMETER Department
    Office, Design or Management.

.PARAMETER Password
    Initial password. If omitted, the script asks for it. The user must change
    it at first logon.

.EXAMPLE
    .\New-TauUser.ps1 -Name "Aigerim Nurlanova" -Department Office -WhatIf
    Shows what would be done, changes nothing.

.EXAMPLE
    .\New-TauUser.ps1 -Name "Aigerim Nurlanova" -Department Office
    Creates the account (asks for the initial password).
#>
#Requires -Version 5.1
#Requires -RunAsAdministrator
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z]+([ -][A-Za-z]+)+$')]
    [string]$Name,

    [Parameter(Mandatory = $true)]
    [ValidateSet('Office', 'Design', 'Management')]
    [string]$Department,

    [securestring]$Password,

    [string]$DataRoot = 'C:\TauData',

    [string]$LogFile = 'C:\TauData\Logs\onboarding.log'
)

$ErrorActionPreference = 'Stop'

function Write-TauLog {
    param([string]$Message, [string]$Level = 'INFO')
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    Write-Host $line
    # -WhatIf:$false: the log is written even in a -WhatIf run
    Add-Content -Path $LogFile -Value $line -WhatIf:$false
}

$logDir = Split-Path -Path $LogFile -Parent
if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force -WhatIf:$false | Out-Null
}

$parts      = $Name.Trim() -split '[ -]+'
$userName   = ($parts[0] + $parts[-1].Substring(0, 1)).ToLower()
if ($userName.Length -gt 20) { $userName = $userName.Substring(0, 20) }
$groupName  = "Tau-$Department"
$userFolder = Join-Path $DataRoot "Users\$userName"

Write-TauLog "Onboarding '$Name' as $userName ($Department), WhatIf=$WhatIfPreference, by $env:USERNAME"

# 1. Department group
if (Get-LocalGroup -Name $groupName -ErrorAction SilentlyContinue) {
    Write-TauLog "Group $groupName already exists"
}
elseif ($PSCmdlet.ShouldProcess($groupName, 'Create local group')) {
    New-LocalGroup -Name $groupName -Description "Tau Coffee $Department staff" | Out-Null
    Write-TauLog "Created group $groupName"
}

# 2. User account
if (Get-LocalUser -Name $userName -ErrorAction SilentlyContinue) {
    Write-TauLog "User $userName already exists - not changed"
}
elseif ($PSCmdlet.ShouldProcess($userName, "Create local user for '$Name'")) {
    if (-not $Password) {
        $Password = Read-Host -Prompt "Initial password for $userName" -AsSecureString
    }
    New-LocalUser -Name $userName -FullName $Name -Password $Password `
        -Description "Tau Coffee - $Department" | Out-Null
    & net.exe user $userName /logonpasswordchg:yes | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "net user /logonpasswordchg failed ($LASTEXITCODE)" }
    Write-TauLog "Created user $userName (must change password at first logon)"
}

# 3. Group membership. Built-in Users is found by SID so the script also
#    works on a Russian- or Kazakh-language Windows.
$usersGroup = (Get-LocalGroup -SID 'S-1-5-32-545').Name
foreach ($g in @($usersGroup, $groupName)) {
    if ($PSCmdlet.ShouldProcess("$userName -> $g", 'Add to group')) {
        try {
            Add-LocalGroupMember -Group $g -Member $userName -ErrorAction Stop
            Write-TauLog "Added $userName to $g"
        }
        catch {
            if ($_.FullyQualifiedErrorId -like 'MemberExists*') {
                Write-TauLog "$userName already in $g"
            }
            else { throw }
        }
    }
}

# 4. Private data folder: only the user, Administrators and SYSTEM
if (Test-Path $userFolder) {
    Write-TauLog "Folder $userFolder already exists"
}
elseif ($PSCmdlet.ShouldProcess($userFolder, 'Create folder')) {
    New-Item -ItemType Directory -Path $userFolder -Force | Out-Null
    Write-TauLog "Created folder $userFolder"
}

if ($PSCmdlet.ShouldProcess($userFolder, "Set permissions for $userName")) {
    # /grant:r replaces earlier grants, so a second run gives the same result
    & icacls.exe $userFolder /inheritance:r /grant:r `
        '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' "${userName}:(OI)(CI)M" | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "icacls failed ($LASTEXITCODE)" }
    Write-TauLog "Permissions set on $userFolder"
}

Write-TauLog "Done: $userName"
