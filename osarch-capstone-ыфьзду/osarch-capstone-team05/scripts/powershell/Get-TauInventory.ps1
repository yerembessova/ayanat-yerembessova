<#
.SYNOPSIS
    Collects hardware and OS inventory from Tau Coffee Windows PCs into a CSV.

.DESCRIPTION
    Purpose : one row per PC per run: model, serial, CPU, RAM, free space on C:,
              OS version, last boot. Rows are appended, so the CSV becomes a
              history (useful to see a disk filling up over months).
    Why PowerShell: Get-CimInstance returns typed objects straight from WMI and
              Export-Csv writes them without any text parsing.
    Remote PCs need WinRM enabled (Enable-PSRemoting); the local PC does not.

.PARAMETER ComputerName
    One or more PCs. Default: this PC.

.PARAMETER OutFile
    CSV to append to. Default: C:\TauData\Inventory\inventory.csv

.PARAMETER CopyTo
    Optional folder to copy the CSV to, e.g. \\srv-tau01\share\management\it

.EXAMPLE
    .\Get-TauInventory.ps1
.EXAMPLE
    .\Get-TauInventory.ps1 -CopyTo \\srv-tau01\share\management\it
#>
#Requires -Version 5.1
[CmdletBinding()]
param(
    [string[]]$ComputerName = @($env:COMPUTERNAME),
    [string]$OutFile = 'C:\TauData\Inventory\inventory.csv',
    [string]$CopyTo
)

$ErrorActionPreference = 'Stop'

$outDir = Split-Path -Path $OutFile -Parent
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }

$rows = foreach ($pc in $ComputerName) {
    $cim = @{ ErrorAction = 'Stop' }
    if ($pc -ne $env:COMPUTERNAME -and $pc -ne 'localhost') { $cim.ComputerName = $pc }
    try {
        $os   = Get-CimInstance -ClassName Win32_OperatingSystem @cim
        $cs   = Get-CimInstance -ClassName Win32_ComputerSystem @cim
        $bios = Get-CimInstance -ClassName Win32_BIOS @cim
        $cpus = @(Get-CimInstance -ClassName Win32_Processor @cim)
        $disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='C:'" @cim

        [pscustomobject]@{
            CollectedAt  = Get-Date -Format 'yyyy-MM-dd HH:mm'
            Computer     = $cs.Name
            Manufacturer = $cs.Manufacturer
            Model        = $cs.Model
            Serial       = $bios.SerialNumber
            CPU          = $cpus[0].Name.Trim()
            Cores        = ($cpus | Measure-Object -Property NumberOfCores -Sum).Sum
            RAM_GB       = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
            C_Size_GB    = [math]::Round($disk.Size / 1GB, 1)
            C_Free_GB    = [math]::Round($disk.FreeSpace / 1GB, 1)
            C_Free_Pct   = [math]::Round(100 * $disk.FreeSpace / $disk.Size, 0)
            OS           = $os.Caption
            OSBuild      = $os.BuildNumber
            LastBoot     = $os.LastBootUpTime.ToString('yyyy-MM-dd HH:mm')
        }
    }
    catch {
        Write-Warning "${pc}: $($_.Exception.Message)"
    }
}

if (-not $rows) { throw 'No inventory collected.' }

$rows | Export-Csv -Path $OutFile -NoTypeInformation -Append -Encoding UTF8
Write-Host "Appended $(@($rows).Count) row(s) to $OutFile"

if ($CopyTo) {
    Copy-Item -Path $OutFile -Destination $CopyTo -Force
    Write-Host "Copied to $CopyTo"
}

$rows | Format-Table Computer, Model, Serial, RAM_GB, C_Free_GB, C_Free_Pct, OSBuild -AutoSize
